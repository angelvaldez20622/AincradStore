<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import { useAuthStore } from '@/store/auth'
import { useCarritoStore } from '@/store/carrito'
import { usePedidosStore, type Pedido } from '@/store/pedidos'
import { dinero, etiquetaEnvio, etiquetaPago } from '@/utils/utils'
import EstadoPedido from '@/modules/home/components/EstadoPedido.vue'

const route = useRoute()
const auth = useAuthStore()
const carrito = useCarritoStore()
const pedidos = usePedidosStore()
const pedido = ref<Pedido | null>(null)
const error = ref('')
const pagando = ref(false)

async function cargar() {
  const r = await pedidos.obtener(String(route.params.numero), String(route.query.correo ?? ''))
  if (r.status) pedido.value = r.data as Pedido
  else error.value = r.message || 'Pedido no encontrado'
}

async function pagarSimulado() {
  error.value = ''
  pagando.value = true
  const r = await pedidos.pagar(pedido.value!.numero)
  pagando.value = false
  if (!r.status) return (error.value = r.message || 'No se pudo registrar el pago.')
  await cargar()
}

onMounted(async () => {
  await cargar()
  // Solo se vacía el carrito cuando se llega recién del checkout (viene con el correo en la URL)
  if (pedido.value && route.query.correo && route.query.origen !== 'correo') carrito.vaciar()
})

</script>

<template>
  <section class="pedido pagina ancho-720">
    <p v-if="error" class="texto-error">{{ error }}</p>

    <template v-if="pedido">
      <h1 class="titulo-pagina">{{ route.query.correo && route.query.origen !== 'correo' ? '¡Gracias por tu compra!' : 'Tu pedido' }}</h1>
      <p>Pedido <b>{{ pedido.numero }}</b> · <EstadoPedido :estado="pedido.estado" /></p>

      <p v-if="auth.autenticado && pedido.idUsuario !== null" class="nota">
        Este pedido quedó guardado en tu cuenta, en Configuración → Mis compras.
      </p>
      <p v-else class="nota">
        Guarda este número: con él y tu correo puedes consultar tu pedido. Si inicias sesión antes de comprar,
        tus pedidos quedan guardados en tu cuenta.
      </p>

      <div v-if="pedido.estado === 'Pendiente de pago'" class="pago caja anim-subir">
        <template v-if="pedido.metodoPago === 'transferencia'">
          <h2>Instrucciones de transferencia</h2>
          <p>
            Deposita <b>{{ dinero(pedido.total) }}</b> a la cuenta del negocio (CLABE: <i>pendiente de configurar</i>)
            con el número de pedido como concepto. Despachamos cuando veamos el depósito acreditado.
          </p>
        </template>
        <template v-else>
          <h2>Pago con {{ etiquetaPago[pedido.metodoPago] }}</h2>
          <p class="nota">Pasarela de pruebas: no se cobra dinero real ni se piden datos de tarjeta.</p>
          <button class="btn-lima btn-grande" :disabled="pagando" @click="pagarSimulado">
            {{ pagando ? 'Procesando…' : `Pagar ${dinero(pedido.total)} (simulado)` }}
          </button>
        </template>
      </div>

      <div class="caja anim-subir" style="--i: 1">
        <div v-for="i in pedido.items" :key="i.idProducto" class="linea">
          <span>{{ i.cantidad }} × {{ i.nombre }}</span>
          <span>{{ dinero(i.precio * i.cantidad) }}</span>
        </div>
        <div v-if="pedido.descuento > 0" class="linea desc">
          <span>Cupón {{ pedido.cuponCodigo }}</span><span>−{{ dinero(pedido.descuento) }}</span>
        </div>
        <div class="linea">
          <span>Envío ({{ etiquetaEnvio[pedido.metodoEnvio] ?? pedido.metodoEnvio }})</span>
          <span>{{ pedido.costoEnvio ? dinero(pedido.costoEnvio) : 'Gratis' }}</span>
        </div>
        <div class="linea total"><span>Total</span><span>{{ dinero(pedido.total) }}</span></div>
        <p class="nota">
          Enviar a: {{ pedido.nombre }}, {{ pedido.direccion }}, {{ pedido.ciudad }}, {{ pedido.estadoEnvio }} {{ pedido.cp }}
        </p>
      </div>

      <p class="enlaces">
        <RouterLink v-if="auth.autenticado" to="/configuracion" class="btn-secundario">Ir a mis compras</RouterLink>
        <RouterLink to="/" class="btn-lima">Seguir comprando</RouterLink>
      </p>
    </template>
  </section>
</template>

<style scoped>
.pedido { color: var(--text); }
.pago, .caja { margin: 16px 0; }
.linea { display: flex; justify-content: space-between; padding: 6px 0; }
.desc { color: var(--lime); }
.total { font-weight: 700; border-top: 1px solid var(--line); margin-top: 6px; padding-top: 10px; }
.enlaces { display: flex; flex-wrap: wrap; gap: 12px; }
</style>
