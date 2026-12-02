<script setup lang="ts">
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useCarritoStore } from '@/store/carrito'
import { useAuthStore } from '@/store/auth'
import { usePedidosStore, type Cotizacion, type DatosEnvio } from '@/store/pedidos'
import { dinero, enOferta, esCorreoValido, precioFinal, leerEnvioLocal, guardarEnvioLocal } from '@/utils/utils'
import AvisosCarrito from '@/modules/home/components/AvisosCarrito.vue'

const router = useRouter()
const carrito = useCarritoStore()
const auth = useAuthStore()
const pedidos = usePedidosStore()

const f = reactive({
  correo: auth.usuario?.correo ?? '',
  nombre: auth.usuario?.nombre ?? '',
  telefono: '',
  direccion: '',
  ciudad: '',
  estadoEnvio: 'Sinaloa',
  cp: '',
  metodoEnvio: 'estandar',
  metodoPago: 'tarjeta',
  aviso: false,
})

const cuponTexto = ref('')
const cuponActivo = ref('')
const cot = ref<Cotizacion | null>(null)
const error = ref('')
const enviando = ref(false)

const opcionesEnvio = [
  { id: 'estandar', nombre: 'Paquetería estándar', tiempo: '3 a 5 días hábiles' },
  { id: 'express', nombre: 'Express', tiempo: '1 a 2 días hábiles' },
  { id: 'recoger', nombre: 'Recoger en persona', tiempo: 'Coordinamos por WhatsApp' },
]
const opcionesPago = [
  { id: 'tarjeta', nombre: 'Tarjeta de crédito o débito' },
  { id: 'mercadopago', nombre: 'Mercado Pago' },
  { id: 'paypal', nombre: 'PayPal' },
  { id: 'transferencia', nombre: 'Transferencia (SPEI)' },
]

const lineas = computed(() => carrito.items.map((i) => ({ id: i.producto.id, cantidad: i.cantidad })))

// Los números mostrados vienen SIEMPRE del servidor (precio vigente, cupón y envío)
async function cotizar() {
  if (!lineas.value.length) {
    cot.value = null
    return
  }
  const r = await pedidos.cotizar({
    items: lineas.value,
    metodoEnvio: f.metodoEnvio,
    cupon: cuponActivo.value || null,
    correo: f.correo,
  })
  if (r.status) {
    cot.value = r.data as Cotizacion
    error.value = ''
  } else {
    error.value = r.message || 'No se pudo calcular tu pedido.'
  }
}

function aplicarCupon() {
  cuponActivo.value = cuponTexto.value.trim().toUpperCase()
}
function quitarCupon() {
  cuponTexto.value = ''
  cuponActivo.value = ''
}

watch([() => f.metodoEnvio, cuponActivo, () => carrito.items], cotizar, { deep: true })


async function precargarEnvio() {
  let datos: Partial<DatosEnvio> = {}
  if (auth.autenticado) {
    const r = await pedidos.datosEnvio()
    if (r.status) datos = r.data as DatosEnvio
  } else {
    datos = leerEnvioLocal()
  }
  f.correo ||= auth.usuario?.correo ?? ''
  f.nombre ||= auth.usuario?.nombre ?? ''
  f.telefono ||= datos.telefono ?? ''
  f.direccion ||= datos.direccion ?? ''
  f.ciudad ||= datos.ciudad ?? ''
  f.cp ||= datos.cp ?? ''
  if (datos.estadoEnvio) f.estadoEnvio = datos.estadoEnvio
}

onMounted(async () => {
  await precargarEnvio()
  await carrito.revalidar()
  await cotizar()
})

async function confirmar() {
  error.value = ''
  if (!esCorreoValido(f.correo) || !f.nombre || !f.telefono || !f.direccion || !f.ciudad || !f.cp)
    return (error.value = 'Completa todos tus datos de envío.')
  if (!f.aviso) return (error.value = 'Debes aceptar el Aviso de Privacidad.')

  enviando.value = true
  const r = await pedidos.crear({
    correo: f.correo,
    nombre: f.nombre,
    telefono: f.telefono,
    direccion: f.direccion,
    ciudad: f.ciudad,
    estadoEnvio: f.estadoEnvio,
    cp: f.cp,
    metodoEnvio: f.metodoEnvio,
    metodoPago: f.metodoPago,
    cupon: cot.value?.cupon ?? null, // solo se manda si el servidor lo aceptó
    items: lineas.value,
  })
  enviando.value = false

  if (!r.status) {
    error.value = r.message || 'No se pudo crear el pedido.'
    return cotizar()
  }
  
  if (!auth.autenticado) {
    guardarEnvioLocal({
      telefono: f.telefono,
      direccion: f.direccion,
      ciudad: f.ciudad,
      estadoEnvio: f.estadoEnvio,
      cp: f.cp,
    })
  }
  router.push({ name: 'pedido', params: { numero: r.data.numero }, query: { correo: f.correo } })
}
</script>

<template>
  <section class="checkout pagina ancho-1100">
    <h1 class="titulo-pagina">Finalizar compra</h1>
    <p v-if="!carrito.items.length" class="vacio">Tu carrito está vacío.</p>

    <div v-else class="grid">
      <div class="col">
        <AvisosCarrito class="avisos-checkout" />

        <div class="bloque caja anim-subir" style="--i: 0">
          <h2>1. Datos de envío</h2>
          <p class="nota">
            {{ auth.autenticado
              ? 'Guardamos tu teléfono y dirección en tu cuenta para tu próxima compra.'
              : 'Puedes comprar como invitado. Recordamos tus datos en este navegador; si inicias sesión, el pedido queda en tu cuenta.' }}
          </p>
          <input class="input" v-model="f.correo" type="email" placeholder="Correo" @blur="cotizar" />
          <input class="input" v-model="f.nombre" placeholder="Nombre completo" />
          <input class="input" v-model="f.telefono" placeholder="Teléfono / WhatsApp" />
          <input class="input" v-model="f.direccion" placeholder="Calle y número" />
          <div class="fila">
            <input class="input" v-model="f.ciudad" placeholder="Ciudad" />
            <input class="input" v-model="f.estadoEnvio" placeholder="Estado" />
            <input class="input" v-model="f.cp" placeholder="C.P." />
          </div>
        </div>

        <div class="bloque caja anim-subir" style="--i: 1">
          <h2>2. Método de envío</h2>
          <label v-for="o in opcionesEnvio" :key="o.id" class="opcion">
            <input v-model="f.metodoEnvio" type="radio" :value="o.id" />
            <span><b>{{ o.nombre }}</b><small>{{ o.tiempo }}</small></span>
            <em v-if="o.id === 'recoger'">Gratis</em>
            <em v-else-if="o.id === 'express'">{{ dinero(179) }}</em>
            <em v-else>{{ dinero(99) }}<small> · gratis desde {{ dinero(1000) }}</small></em>
          </label>
        </div>

        <div class="bloque caja anim-subir" style="--i: 2">
          <h2>3. Pago</h2>
          <label v-for="o in opcionesPago" :key="o.id" class="opcion">
            <input v-model="f.metodoPago" type="radio" :value="o.id" />
            <span><b>{{ o.nombre }}</b></span>
          </label>
          <p class="nota">
            Tus datos de tarjeta nunca pasan por nuestro servidor; se capturan en la pasarela de pago.
            <template v-if="f.metodoPago === 'transferencia'">
              Con transferencia el pedido queda "Pendiente de pago" y se despacha hasta ver el depósito.
            </template>
          </p>
        </div>
      </div>

      <aside class="resumen caja anim-subir" style="--i: 1">
        <h2>Resumen</h2>
        <div v-for="i in carrito.items" :key="i.producto.id" class="linea">
          <span>
            {{ i.cantidad }} × {{ i.producto.nombre }}
            <small v-if="enOferta(i.producto)" class="oferta">En oferta</small>
          </span>
          <span>{{ dinero(precioFinal(i.producto) * i.cantidad) }}</span>
        </div>

        <div class="cupon">
          <template v-if="!cot?.cupon">
            <input class="input" v-model="cuponTexto" placeholder="Cupón de descuento" @keyup.enter="aplicarCupon" />
            <button type="button" class="btn-secundario" @click="aplicarCupon">Aplicar</button>
          </template>
          <p v-else class="ok">
            Cupón {{ cot.cupon }} aplicado
            <button type="button" class="btn-texto peligro" @click="quitarCupon">Quitar</button>
          </p>
        </div>
        <p v-if="cuponActivo && cot && !cot.cupon && cot.mensaje" class="texto-error">{{ cot.mensaje }}</p>
        <p class="nota">Los cupones descuentan solo sobre el precio normal de productos sin oferta.</p>

        <template v-if="cot">
          <div class="linea"><span>Subtotal (IVA incluido)</span><span>{{ dinero(cot.subtotal) }}</span></div>
          <div v-if="cot.descuento > 0" class="linea desc">
            <span>Descuento cupón</span><span>−{{ dinero(cot.descuento) }}</span>
          </div>
          <div class="linea">
            <span>Envío</span><span>{{ cot.costoEnvio ? dinero(cot.costoEnvio) : 'Gratis' }}</span>
          </div>
          <p
            v-if="f.metodoEnvio === 'estandar' && cot.costoEnvio > 0"
            class="nota"
          >
            Agrega {{ dinero(Math.max(0, cot.envioGratisDesde - (cot.subtotal - cot.descuento))) }} más y el envío estándar es gratis.
          </p>
          <div class="linea total"><span>Total</span><span>{{ dinero(cot.total) }}</span></div>
        </template>

        <label class="aviso"><input v-model="f.aviso" type="checkbox" /> He leído el Aviso de Privacidad</label>
        <p v-if="error" class="texto-error">{{ error }}</p>
        <button class="btn-lima btn-bloque btn-grande" :disabled="enviando || !cot" @click="confirmar">
          {{ enviando ? 'Creando pedido…' : 'Confirmar pedido' }}
        </button>
      </aside>
    </div>
  </section>
</template>

<style scoped>
.checkout { color: var(--text); }
.grid { display: grid; grid-template-columns: 1fr 360px; gap: 24px; align-items: start; }
.bloque, .resumen { margin-bottom: 16px; }
.bloque input.input { margin: 6px 0; }
.fila { display: grid; grid-template-columns: 2fr 2fr 1fr; gap: 8px; }
.opcion {
  display: flex; align-items: center; gap: 10px; padding: 10px; margin: 6px 0;
  border: 1px solid var(--line); border-radius: 10px; cursor: pointer;
  transition: border-color 0.2s ease, background 0.2s ease, transform 0.15s ease;
}
.opcion:hover { border-color: var(--violet); background: rgba(124, 58, 237, 0.08); transform: translateX(3px); }
.opcion span { flex: 1; display: flex; flex-direction: column; }
.opcion small { color: var(--muted); font-size: 12px; }
.opcion em { font-style: normal; font-weight: 700; text-align: right; }
.linea { display: flex; justify-content: space-between; gap: 8px; padding: 6px 0; font-size: 14px; }
.linea .oferta { margin-left: 6px; color: var(--lime); font-size: 11px; }
.desc { color: var(--lime); }
.total { font-weight: 700; font-size: 18px; border-top: 1px solid var(--line); margin-top: 6px; padding-top: 12px; }
.cupon { display: flex; gap: 8px; margin: 12px 0 4px; }
.cupon input { flex: 1; width: auto; text-transform: uppercase; }
.ok { color: var(--lime); font-size: 14px; margin: 0; }
.btn-texto { margin-left: 8px; text-decoration: underline; }
.aviso { display: block; margin: 12px 0; font-size: 13px; }
.avisos-checkout :deep(.avisos) { margin: 0 0 16px; }
@media (max-width: 800px) { .grid { grid-template-columns: 1fr; } }
</style>
