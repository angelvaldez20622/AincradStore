<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { storeToRefs } from 'pinia'
import { useAuthStore } from '@/store/auth'
import { useProductosStore } from '@/store/productos'
import { imagenOptimizada } from '@/utils/imagenes'
import { mxn, enOferta, precioFinal } from '@/utils/utils'

const auth = useAuthStore()
const store = useProductosStore()
const { Gestion: articulos } = storeToRefs(store)

const cargando = ref(true)
const error = ref('')

const titulo = computed(() => (auth.usuario?.rol === 'admin' ? 'Artículos' : 'Mis artículos'))

// Tiene precio de oferta guardado pero ya no está vigente
const ofertaVencida = (a: (typeof articulos.value)[number]) => a.precioOferta != null && !enOferta(a)

async function cargar() {
  cargando.value = true
  error.value = ''
  const resp = await store.getMisProductos()
  if (!resp.status) error.value = resp.message || 'No se pudieron cargar los artículos.'
  cargando.value = false
}

async function eliminar(id: number, nombre: string) {
  if (!window.confirm(`¿Eliminar "${nombre}"? Dejará de mostrarse en la tienda.`)) return
  error.value = ''
  const resp = await store.eliminarProducto(id)
  if (!resp.status) {
    error.value = resp.message || 'No se pudo eliminar el artículo.'
    return
  }
  cargar()
}

onMounted(cargar)
</script>

<template>
  <main class="page">
    <div class="encabezado">
      <h1>{{ titulo }}</h1>
      <RouterLink class="btn" :to="{ name: 'articulo-nuevo' }">Agregar artículo</RouterLink>
    </div>

    <p v-if="error" class="aviso error" role="alert">{{ error }}</p>
    <p v-else-if="cargando" class="aviso">Cargando…</p>
    <p v-else-if="articulos.length === 0" class="aviso">
      Aún no tienes artículos. Agrega el primero con el botón de arriba.
    </p>

    <ul v-else class="lista">
      <li v-for="a in articulos" :key="a.id" class="item">
        <div class="miniatura">
          <img v-if="a.imagenUrl" :src="imagenOptimizada(a.imagenUrl, 160)" :alt="a.nombre" loading="lazy" />
          <span v-else aria-hidden="true">🎮</span>
        </div>

        <div class="datos">
          <strong>{{ a.nombre }}</strong>
          <span class="meta">{{ a.categoria }} · {{ a.condicion }} · Stock: {{ a.stock }}</span>
          <span class="precio">
            {{ mxn.format(precioFinal(a)) }}
            <s v-if="enOferta(a)">{{ mxn.format(a.precio) }}</s>
            <span v-if="ofertaVencida(a)" class="vencida">Oferta vencida</span>
          </span>
        </div>

        <div class="acciones">
          <RouterLink class="editar" :to="{ name: 'articulo-editar', params: { id: a.id } }">Editar</RouterLink>
          <button type="button" class="eliminar" @click="eliminar(a.id, a.nombre)">Eliminar</button>
        </div>
      </li>
    </ul>
  </main>
</template>

<style scoped>
.page {
  max-width: 900px;
  margin: 0 auto;
  padding: 28px 20px 64px;
}
.encabezado {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin-bottom: 20px;
}
h1 {
  margin: 0;
  font-family: var(--font-display);
  font-size: clamp(26px, 3.5vw, 34px);
}
.btn {
  background: var(--lime);
  color: var(--lime-ink);
  border-radius: 10px;
  padding: 10px 18px;
  font-weight: 700;
  font-size: 14px;
  text-decoration: none;
  white-space: nowrap;
}
.aviso {
  color: var(--muted);
  font-size: 14px;
}
.aviso.error {
  color: #fca5a5;
  background: rgba(239, 68, 68, 0.1);
  border: 1px solid rgba(239, 68, 68, 0.3);
  border-radius: 10px;
  padding: 10px 12px;
}
.lista {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.item {
  display: grid;
  grid-template-columns: 72px 1fr auto;
  gap: 16px;
  align-items: center;
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 14px;
  padding: 12px 16px;
}
.miniatura {
  display: grid;
  place-items: center;
  width: 72px;
  height: 72px;
  background: var(--bg);
  border-radius: 10px;
  overflow: hidden;
  font-size: 28px;
}
.miniatura img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.datos {
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}
.datos strong {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.meta {
  font-size: 12px;
  color: var(--muted);
}
.precio {
  font-weight: 700;
}
.precio s {
  margin-left: 6px;
  font-weight: 400;
  font-size: 12px;
  color: var(--muted);
}
.vencida {
  margin-left: 8px;
  font-weight: 600;
  font-size: 11px;
  color: #fbbf24;
}
.acciones {
  display: flex;
  gap: 8px;
}
.editar,
.eliminar {
  border-radius: 8px;
  padding: 8px 14px;
  font-size: 13px;
  font-weight: 600;
  text-decoration: none;
}
.editar {
  background: var(--surface-2);
  color: var(--text);
  border: 1px solid var(--line);
}
.eliminar {
  background: transparent;
  color: #fca5a5;
  border: 1px solid rgba(239, 68, 68, 0.4);
}
.btn:focus-visible,
.editar:focus-visible,
.eliminar:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}

@media (max-width: 640px) {
  .item {
    grid-template-columns: 72px 1fr;
  }
  .acciones {
    grid-column: 1 / -1;
  }
}
</style>