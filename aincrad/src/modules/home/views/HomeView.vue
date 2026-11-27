<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { storeToRefs } from 'pinia'
import ProductCard from '@/modules/home/components/ProductCard.vue'
import OfertasDia from '@/modules/home/components/OfertasDia.vue'
import { useProductosStore } from '@/store/productos'
import { useCarritoStore } from '@/store/carrito'

const route = useRoute()
const productosStore = useProductosStore()
const carrito = useCarritoStore()
const { ListadoProductos: productos, Categorias: categorias } = storeToRefs(productosStore)

const idCategoria = ref<number | null>(null)
const cargando = ref(true)
const error = ref('')
const sinResultados = ref(false)

const buscar = computed(() => String(route.query.buscar ?? '').trim())

async function cargar() {
  cargando.value = true
  error.value = ''
  sinResultados.value = false

  const resp = await productosStore.getListadoProductos({ buscar: buscar.value, idCategoria: idCategoria.value })

  if (!resp.status) {
    error.value = 'No se pudieron cargar los productos. Verifica que la API esté encendida.'
  } else if (productosStore.ListadoProductos.length === 0 && (buscar.value || idCategoria.value)) {
    // Sin resultados: mostrar los más vendidos en lugar de una página vacía
    sinResultados.value = true
    await productosStore.getListadoProductos({ orden: 'vendidos' })
  }
  cargando.value = false
}

function elegirCategoria(id: number | null) {
  idCategoria.value = id
  cargar()
}

watch(buscar, cargar)

onMounted(async () => {
  await productosStore.getCategorias() // si falla, las pestañas solo muestran "Todos"
  cargar()
})
</script>

<template>
  <main class="page">
    <OfertasDia v-if="!buscar" />

    <nav class="tabs" aria-label="Categorías">
      <button type="button" class="tab" :class="{ active: idCategoria === null }" @click="elegirCategoria(null)">
        Todos
      </button>
      <button
        v-for="cat in categorias"
        :key="cat.id"
        type="button"
        class="tab"
        :class="{ active: idCategoria === cat.id }"
        @click="elegirCategoria(cat.id)"
      >
        {{ cat.nombre }}
      </button>
    </nav>

    <p class="eyebrow">Tu siguiente partida empieza aquí</p>
    <h1>Productos destacados</h1>
    <p class="lead">Controles, periféricos y accesorios para jugar a tu manera.</p>

    <p v-if="sinResultados" class="aviso">
      No encontramos coincidencias. Mira lo que más se está vendiendo:
    </p>
    <p v-if="error" class="aviso error" role="alert">{{ error }}</p>
    <p v-else-if="cargando" class="aviso">Cargando productos…</p>

    <section v-if="!error" class="grid" aria-live="polite">
      <ProductCard v-for="p in productos" :key="p.id" :producto="p" @agregar="carrito.agregar($event)" />
    </section>
  </main>
</template>

<style scoped>
.page {
  max-width: 1200px;
  margin: 0 auto;
  padding: 20px 20px 64px;
}

.tabs {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 28px;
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

.eyebrow {
  margin: 0 0 8px;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: var(--cyan);
}
h1 {
  margin: 0 0 8px;
  font-family: var(--font-display);
  font-size: clamp(28px, 4vw, 38px);
  font-weight: 700;
}
.lead {
  margin: 0 0 24px;
  color: var(--muted);
  font-size: 14px;
}

.aviso {
  margin: 0 0 16px;
  color: var(--muted);
  font-size: 14px;
}
.aviso.error {
  color: #fca5a5;
  background: rgba(239, 68, 68, 0.1);
  border: 1px solid rgba(239, 68, 68, 0.3);
  border-radius: 10px;
  padding: 12px 14px;
}

.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(230px, 1fr));
  gap: 18px;
}
</style>