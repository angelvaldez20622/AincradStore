<script setup lang="ts">
import { ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/store/auth'
import { usePedidosStore, type Pedido } from '@/store/pedidos'
import { dinero, formatearFecha, etiquetaPago } from '@/utils/utils'
import EstadoPedido from '@/modules/home/components/EstadoPedido.vue'

const auth = useAuthStore()
const pedidos = usePedidosStore()
const router = useRouter()

const seccion = ref<'cuenta' | 'compras'>('cuenta')
const compras = ref<Pedido[]>([])
const cargando = ref(false)
const error = ref('')

async function cargarCompras() {
  cargando.value = true
  error.value = ''
  const r = await pedidos.mis()
  cargando.value = false
  if (r.status) compras.value = r.data as Pedido[]
  else error.value = r.message || 'No se pudieron cargar tus compras.'
}

// Las compras se piden al abrir la pestaña
watch(seccion, (s) => {
  if (s === 'compras') cargarCompras()
})

// Si se cierra la sesión estando aquí, regresa al inicio
watch(
  () => auth.token,
  (token) => {
    if (!token) router.replace({ name: 'home' })
  },
)
</script>

<template>
  <main class="pagina ancho-800">
    <h1 class="titulo-pagina">Configuración</h1>

    <nav class="tabs" aria-label="Secciones de la cuenta">
      <button type="button" class="tab" :class="{ active: seccion === 'cuenta' }" @click="seccion = 'cuenta'">
        Mi cuenta
      </button>
      <button type="button" class="tab" :class="{ active: seccion === 'compras' }" @click="seccion = 'compras'">
        Mis compras
      </button>
    </nav>

    <section v-if="seccion === 'cuenta'" class="caja-lg anim-fade">
      <p v-if="!auth.usuario" class="vacio">Cargando tu cuenta…</p>
      <dl v-else class="datos">
        <dt>Nombre</dt>
        <dd>{{ auth.usuario.nombre }}</dd>
        <dt>Correo</dt>
        <dd>{{ auth.usuario.correo }}</dd>
        <dt>Tipo de cuenta</dt>
        <dd>{{ auth.rolEtiqueta }}</dd>
      </dl>
    </section>

    <section v-else class="caja-lg anim-fade">
      <p v-if="cargando" class="vacio">Cargando tus compras…</p>
      <p v-else-if="error" class="texto-error">{{ error }}</p>

      <div v-else-if="compras.length === 0" class="vacio">
        <p><strong>Aún no tienes compras</strong></p>
        <p>Cuando completes un pedido con tu sesión iniciada, aparecerá aquí.</p>
        <RouterLink class="btn-lima" :to="{ name: 'home' }">Ir a la tienda</RouterLink>
      </div>

      <ul v-else class="compras lista-limpia">
        <li v-for="(c, i) in compras" :key="c.numero" class="anim-lado" :style="{ '--i': i }">
          <RouterLink class="compra tarjeta-viva" :to="{ name: 'pedido', params: { numero: c.numero } }">
            <div class="arriba">
              <strong>{{ c.numero }}</strong>
              <EstadoPedido :estado="c.estado" />
            </div>
            <div class="abajo">
              <span>{{ formatearFecha(c.creado) }}</span>
              <span>{{ c.articulos }} {{ c.articulos === 1 ? 'artículo' : 'artículos' }}</span>
              <span>{{ etiquetaPago[c.metodoPago] ?? c.metodoPago }}</span>
              <strong class="total">{{ dinero(c.total) }}</strong>
            </div>
          </RouterLink>
        </li>
      </ul>
    </section>
  </main>
</template>

<style scoped>
.datos {
  display: grid;
  grid-template-columns: max-content 1fr;
  gap: 14px 28px;
  margin: 0;
  font-size: 15px;
}
.datos dt {
  color: var(--muted);
}
.datos dd {
  margin: 0;
  font-weight: 600;
  overflow-wrap: anywhere;
}
.vacio p {
  margin: 0 0 6px;
}
.vacio strong {
  color: var(--text);
}
.vacio .btn-lima {
  margin-top: 14px;
}
.texto-error {
  text-align: center;
  margin: 0;
}

.compra {
  display: block;
  padding: 14px 16px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--surface-2);
  color: var(--text);
  text-decoration: none;
}
.arriba {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin-bottom: 8px;
}
.abajo {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 16px;
  font-size: 13px;
  color: var(--muted);
}
.total {
  margin-left: auto;
  color: var(--text);
  font-size: 15px;
}
</style>
