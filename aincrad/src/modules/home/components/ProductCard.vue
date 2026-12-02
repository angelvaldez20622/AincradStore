<script setup lang="ts">
import { computed } from 'vue'
import type { Producto } from '@/store/productos'
import { imagenOptimizada } from '@/utils/imagenes'
import { mxn, enOferta, precioFinal } from '@/utils/utils'
import Estrellas from '@/modules/home/components/Estrellas.vue'

const props = defineProps<{ producto: Producto; indice?: number }>()
const emit = defineEmits<{ agregar: [producto: Producto] }>()

const claseCondicion = computed(() => props.producto.condicion.toLowerCase())
const agotado = computed(() => props.producto.stock <= 0)
</script>

<template>
  <article class="card anim-subir" :style="{ '--i': indice ?? 0 }">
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

      <button class="btn-lima btn-bloque" :disabled="agotado" @click="emit('agregar', producto)">
        {{ agotado ? 'Agotado' : 'Agregar al carrito' }}
      </button>
    </div>
  </article>
</template>

<style scoped>
/* ---------- Tarjeta ---------- */
.card {
  position: relative;            /* mantiene el enlace invisible dentro de su tarjeta */
  display: flex;
  flex-direction: column;
  overflow: hidden;
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 16px;
  transition: transform 0.25s ease, box-shadow 0.25s ease, border-color 0.25s ease;
}
.card:hover {
  transform: translateY(-6px);
  box-shadow: 0 14px 30px rgba(198, 243, 92, 0.15);
  border-color: rgba(198, 243, 92, 0.5);
}

/* ---------- Imagen ---------- */
.media {
  position: relative;
  height: 220px;
  overflow: hidden;              /* nada se sale de este espacio */
  margin-bottom: 14px;
  display: grid;
  place-items: center;
  background: radial-gradient(circle at 50% 40%, rgba(124, 58, 237, 0.22), transparent 65%);
}
.media img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  box-sizing: border-box;
  padding: 18px 22px;
  background: #fff;
  border-bottom: 3px solid var(--lime);
  transition: transform 0.35s ease;
}
/* el producto "crece" dentro de su recuadro sin mover el texto */
.card:hover .media img {
  transform: scale(1.07);
}
.placeholder {
  width: 64px;
  height: 64px;
}
.oferta {
  position: absolute;
  top: 10px;
  right: 10px;
  z-index: 2;
  background: var(--lime);
  color: var(--lime-ink);
  font-size: 11px;
  font-weight: 700;
  padding: 3px 9px;
  border-radius: 999px;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  animation: latido 2s ease-in-out infinite;
}

/* ---------- Contenido ---------- */
.body {
  display: flex;
  flex-direction: column;
  flex: 1;
  padding: 0 16px 16px;
}
.badge {
  align-self: flex-start;
  margin-bottom: 10px;
}

/* Nombre del producto: grande y llamativo */
h3 {
  margin: 0 0 8px;
  font-size: 21px;
  font-weight: 800;
  line-height: 1.2;
  letter-spacing: 0.2px;
  min-height: 2.4em;             /* reserva 2 líneas para que las tarjetas queden parejas */
  color: #ffffff;
  transition: color 0.2s ease;
}
.card:hover h3 {
  color: var(--lime);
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

/* El botón queda por encima del enlace que cubre toda la tarjeta */
.btn-lima {
  z-index: 1;
}

/* ---------- Enlace que cubre toda la tarjeta ---------- */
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
</style>
