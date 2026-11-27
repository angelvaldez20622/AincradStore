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
  <main class="page">
    <h1>Configuración</h1>

    <nav class="tabs" aria-label="Secciones de la cuenta">
      <button type="button" class="tab" :class="{ active: seccion === 'cuenta' }" @click="seccion = 'cuenta'">
        Mi cuenta
      </button>
      <button type="button" class="tab" :class="{ active: seccion === 'compras' }" @click="seccion = 'compras'">
        Mis compras
      </button>
    </nav>

    <section v-if="seccion === 'cuenta'" class="tarjeta">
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

    <section v-else class="tarjeta">
      <p v-if="cargando" class="vacio">Cargando tus compras…</p>
      <p v-else-if="error" class="error">{{ error }}</p>

      <div v-else-if="compras.length === 0" class="vacio">
        <p><strong>Aún no tienes compras</strong></p>
        <p>Cuando completes un pedido con tu sesión iniciada, aparecerá aquí.</p>
        <RouterLink class="btn" :to="{ name: 'home' }">Ir a la tienda</RouterLink>
      </div>

      <ul v-else class="compras">
        <li v-for="c in compras" :key="c.numero">
          <RouterLink class="compra" :to="{ name: 'pedido', params: { numero: c.numero } }">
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
.page {
  max-width: 800px;
  margin: 0 auto;
  padding: 28px 20px 64px;
}
h1 {
  margin: 0 0 20px;
  font-family: var(--font-display);
  font-size: clamp(26px, 3.5vw, 34px);
}
.tabs {
  display: flex;
  gap: 8px;
  margin-bottom: 20px;
}
.tab {
  background: transparent;
  color: var(--muted);
  border: 0;
  border-radius: 999px;
  padding: 7px 16px;
  font-size: 13.5px;
  font-weight: 600;
}
.tab:hover {
  color: var(--text);
}
.tab.active {
  background: var(--lime);
  color: var(--lime-ink);
}
.tab:focus-visible,
.btn:focus-visible,
.compra:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}
.tarjeta {
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 16px;
  padding: 24px;
}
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
.vacio {
  text-align: center;
  color: var(--muted);
  padding: 16px 0;
}
.vacio p {
  margin: 0 0 6px;
}
.vacio strong {
  color: var(--text);
}
.error {
  color: #fca5a5;
  text-align: center;
  margin: 0;
}
.btn {
  display: inline-block;
  margin-top: 14px;
  background: var(--lime);
  color: var(--lime-ink);
  border-radius: 10px;
  padding: 10px 18px;
  font-weight: 700;
  font-size: 14px;
  text-decoration: none;
}

.compras {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 12px;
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
.compra:hover {
  border-color: var(--violet);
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