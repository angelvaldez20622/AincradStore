<script setup lang="ts">
import { computed } from 'vue'
import type { Producto } from '@/store/productos'
import { imagenOptimizada } from '@/utils/imagenes'
import { mxn, enOferta, precioFinal } from '@/utils/utils'
import Estrellas from '@/modules/home/components/Estrellas.vue'

const props = defineProps<{ producto: Producto }>()
const emit = defineEmits<{ agregar: [producto: Producto] }>()

const claseCondicion = computed(() => props.producto.condicion.toLowerCase())
const agotado = computed(() => props.producto.stock <= 0)
</script>

<template>
  <article class="card">
    <div class="media">
      <img
        v-if="producto.imagenUrl"
        :src="imagenOptimizada(producto.imagenUrl, 500)"
        :alt="producto.nombre"
        loading="lazy"
      />
      <svg v-else class="placeholder" viewBox="0 0 64 64" aria-hidden="true">
        <path
          d="M18 22h28a10 10 0 0 1 9.7 7.6l3 12.4a6 6 0 0 1-10.2 5.5L42 42H22l-6.5 5.5A6 6 0 0 1 5.3 42l3-12.4A10 10 0 0 1 18 22Z"
          fill="#8b5cf6"
        />
        <rect x="16" y="29" width="3" height="9" rx="1.5" fill="#1b1033" />
        <rect x="13" y="32" width="9" height="3" rx="1.5" fill="#1b1033" />
        <circle cx="43" cy="30" r="2.4" fill="#c4b5fd" />
        <circle cx="49" cy="35" r="2.4" fill="#c4b5fd" />
      </svg>
      <span v-if="enOferta(producto)" class="oferta">Oferta</span>
    </div>

    <div class="body">
      <span class="badge" :class="claseCondicion">{{ producto.condicion }}</span>
      <h3>
        <RouterLink class="enlace" :to="{ name: 'producto', params: { id: producto.id } }">
          {{ producto.nombre }}
        </RouterLink>
      </h3>
      <div class="valoracion">
        <Estrellas :valor="producto.calificacionPromedio" :total="producto.totalResenas" compacto />
        <span v-if="producto.ventas > 0" class="vendidos">{{ producto.ventas }} vendidos</span>
      </div>
      <p class="desc">{{ producto.descripcion }}</p>
      <p v-if="producto.caracteristicas" class="specs">{{ producto.caracteristicas }}</p>

      <div class="precio">
        <template v-if="enOferta(producto)">
          <strong>{{ mxn.format(precioFinal(producto)) }}</strong>
          <s>{{ mxn.format(producto.precio) }}</s>
        </template>
        <strong v-else>{{ mxn.format(producto.precio) }}</strong>
      </div>

      <button class="btn" :disabled="agotado" @click="emit('agregar', producto)">
        {{ agotado ? 'Agotado' : 'Agregar al carrito' }}
      </button>
    </div>
  </article>
</template>

<style scoped>
.card {
  position: relative;
  display: flex;
  flex-direction: column;
  background: linear-gradient(180deg, #15213b 0%, #0f1830 100%);
  border: 1px solid var(--line);
  border-radius: 16px;
  overflow: hidden;
  transition: transform 0.18s ease, border-color 0.18s ease;
}
.card:hover {
  transform: translateY(-3px);
  border-color: #33466f;
}

.media {
  position: relative;
  height: 130px;
  display: grid;
  place-items: center;
  background: radial-gradient(circle at 50% 40%, rgba(124, 58, 237, 0.22), transparent 65%);
}
.media img {
  max-height: 100%;
  max-width: 100%;
  object-fit: contain;
}
.placeholder {
  width: 64px;
  height: 64px;
}
.oferta {
  position: absolute;
  top: 10px;
  right: 10px;
  background: var(--lime);
  color: var(--lime-ink);
  font-size: 11px;
  font-weight: 700;
  padding: 3px 9px;
  border-radius: 999px;
  text-transform: uppercase;
  letter-spacing: 0.04em;
}

.body {
  display: flex;
  flex-direction: column;
  flex: 1;
  padding: 0 16px 16px;
}

.badge {
  align-self: flex-start;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  padding: 4px 10px;
  border-radius: 999px;
  border: 1px solid transparent;
  margin-bottom: 10px;
}
.badge.original {
  color: #5eead4;
  background: rgba(20, 184, 166, 0.14);
  border-color: rgba(20, 184, 166, 0.35);
}
.badge.reconstruido {
  color: #fbbf24;
  background: rgba(245, 158, 11, 0.14);
  border-color: rgba(245, 158, 11, 0.35);
}
.badge.nuevo {
  color: #7dd3fc;
  background: rgba(56, 189, 248, 0.14);
  border-color: rgba(56, 189, 248, 0.35);
}

h3 {
  margin: 0 0 4px;
  font-size: 15px;
  font-weight: 700;
}
.desc {
  margin: 0 0 10px;
  font-size: 12.5px;
  color: var(--muted);
}
.specs {
  margin: 0 0 12px;
  padding-top: 10px;
  border-top: 1px solid var(--line);
  font-size: 11.5px;
  color: #a9b4cc;
}

.precio {
  margin-top: auto;
  display: flex;
  align-items: baseline;
  gap: 8px;
  margin-bottom: 12px;
}
.precio strong {
  font-size: 22px;
  font-weight: 700;
}
.precio s {
  font-size: 13px;
  color: var(--muted);
}

.btn {
  position: relative;
  z-index: 1;
  width: 100%;
  border: 0;
  border-radius: 10px;
  padding: 10px 14px;
  font-weight: 700;
  font-size: 13.5px;
  color: var(--lime-ink);
  background: var(--lime);
  transition: filter 0.15s ease, transform 0.1s ease;
}
.btn:hover:not(:disabled) {
  filter: brightness(1.08);
}
.btn:active:not(:disabled) {
  transform: scale(0.98);
}
.btn:disabled {
  background: #2a3652;
  color: #7f8bab;
  cursor: not-allowed;
}
.btn:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}

.enlace {
  color: inherit;
  text-decoration: none;
}
.enlace::after {
  content: '';
  position: absolute;
  inset: 0;
  border-radius: 16px;
}
.enlace:focus-visible {
  outline: none;
}
.enlace:focus-visible::after {
  outline: 2px solid var(--cyan);
  outline-offset: -2px;
}
.valoracion {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 4px 10px;
  margin: 0 0 8px;
}
.vendidos {
  font-size: 12px;
  color: var(--muted);
}
</style>