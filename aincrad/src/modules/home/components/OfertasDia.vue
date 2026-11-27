<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useProductosStore, type Producto } from '@/store/productos'
import { useCarritoStore } from '@/store/carrito'
import { imagenOptimizada } from '@/utils/imagenes'
import { mxn, enOferta, precioFinal, porcentajeDescuento, nombreDelDia, cuentaRegresiva } from '@/utils/utils'

type OfertaDia = Producto & { imagenOferta: string | null }
const productos = useProductosStore()
const carrito = useCarritoStore()

const ofertas = ref<OfertaDia[]>([])
const activa = ref(0)
const pausado = ref(false)
const restante = ref('')
const pista = ref<HTMLElement | null>(null)

const dia = computed(() => nombreDelDia())
const reducirMovimiento =
  typeof window !== 'undefined' && window.matchMedia('(prefers-reduced-motion: reduce)').matches

let reloj: ReturnType<typeof setInterval> | undefined
let auto: ReturnType<typeof setInterval> | undefined

async function cargar() {
  const r = await productos.getOfertasDia()
  if (r.status) ofertas.value = (r.data as OfertaDia[]).filter(enOferta)
}

function ir(indice: number) {
  const el = pista.value
  const total = ofertas.value.length
  if (!el || total === 0) return
  const destino = (indice + total) % total
  el.scrollTo({ left: destino * el.clientWidth, behavior: reducirMovimiento ? 'auto' : 'smooth' })
}

// Mantiene el punto activo sincronizado cuando se desliza con el dedo o el mouse
function alDesplazar() {
  const el = pista.value
  if (!el || el.clientWidth === 0) return
  activa.value = Math.round(el.scrollLeft / el.clientWidth)
}

function actualizarReloj() {
  const fin = new Date()
  fin.setHours(24, 0, 0, 0) // las ofertas del día terminan a medianoche
  const ms = fin.getTime() - Date.now()
  restante.value = cuentaRegresiva(ms)
  if (ms <= 1000) cargar() // cambió el día: se piden las nuevas ofertas
}

onMounted(() => {
  cargar()
  actualizarReloj()
  reloj = setInterval(actualizarReloj, 1000)
  if (!reducirMovimiento) {
    auto = setInterval(() => {
      if (!pausado.value && ofertas.value.length > 1) ir(activa.value + 1)
    }, 6000)
  }
})

onUnmounted(() => {
  clearInterval(reloj)
  clearInterval(auto)
})
</script>

<template>
  <section
    v-if="ofertas.length"
    class="ofertas"
    aria-label="Oferta del día"
    @mouseenter="pausado = true"
    @mouseleave="pausado = false"
    @focusin="pausado = true"
    @focusout="pausado = false"
  >
    <header class="cabecera">
      <div>
        <p class="eyebrow">Oferta del día · {{ dia }}</p>
        <h2>Solo hoy, a precio especial</h2>
      </div>
      <p class="reloj" aria-live="off">
        Termina en <strong>{{ restante }}</strong>
      </p>
    </header>

    <div class="marco">
      <button
        v-if="ofertas.length > 1"
        type="button"
        class="flecha izq"
        aria-label="Oferta anterior"
        @click="ir(activa - 1)"
      >
        ‹
      </button>

      <div ref="pista" class="pista" @scroll.passive="alDesplazar">
        <article v-for="p in ofertas" :key="p.id" class="slide">
          <div class="imagen">
            <img
              v-if="p.imagenOferta"
              class="banner"
              :src="imagenOptimizada(p.imagenOferta, 800)"
              :alt="p.nombre"
              loading="lazy"
            />
            <img v-else-if="p.imagenUrl" :src="imagenOptimizada(p.imagenUrl, 600)" :alt="p.nombre" loading="lazy" />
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
            <span class="descuento">-{{ porcentajeDescuento(p) }}%</span>
          </div>

          <div class="texto">
            <span class="categoria">{{ p.categoria }} · {{ p.condicion }}</span>
            <h3>{{ p.nombre }}</h3>
            <p class="desc">{{ p.descripcion }}</p>

            <div class="precio">
              <strong>{{ mxn.format(precioFinal(p)) }}</strong>
              <s>{{ mxn.format(p.precio) }}</s>
            </div>
            <p v-if="p.stock <= 5" class="poco">Últimas {{ p.stock }} piezas</p>

            <div class="acciones">
              <button type="button" class="btn" :disabled="p.stock <= 0" @click="carrito.agregar(p)">
                Agregar al carrito
              </button>
              <RouterLink class="ver" :to="{ name: 'producto', params: { id: p.id } }">Ver detalle</RouterLink>
            </div>
          </div>
        </article>
      </div>

      <button
        v-if="ofertas.length > 1"
        type="button"
        class="flecha der"
        aria-label="Oferta siguiente"
        @click="ir(activa + 1)"
      >
        ›
      </button>
    </div>

    <div v-if="ofertas.length > 1" class="puntos" role="tablist" aria-label="Elegir oferta">
      <button
        v-for="(p, i) in ofertas"
        :key="p.id"
        type="button"
        role="tab"
        :class="{ activo: i === activa }"
        :aria-selected="i === activa"
        :aria-label="`Oferta ${i + 1}: ${p.nombre}`"
        @click="ir(i)"
      ></button>
    </div>
  </section>
</template>

<style scoped>
.ofertas {
  margin-bottom: 36px;
  padding: 20px;
  border: 1px solid var(--line);
  border-radius: 20px;
  background:
    radial-gradient(circle at 85% 0%, rgba(124, 58, 237, 0.28), transparent 55%),
    linear-gradient(180deg, #15213b 0%, #0f1830 100%);
}

.cabecera {
  display: flex;
  justify-content: space-between;
  align-items: flex-end;
  gap: 12px;
  flex-wrap: wrap;
  margin-bottom: 16px;
}
.eyebrow {
  margin: 0 0 4px;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: var(--lime);
}
h2 {
  margin: 0;
  font-family: var(--font-display);
  font-size: clamp(22px, 3vw, 28px);
}
.reloj {
  margin: 0;
  font-size: 13px;
  color: var(--muted);
}
.reloj strong {
  margin-left: 4px;
  padding: 3px 10px;
  border-radius: 8px;
  background: var(--bg);
  color: var(--text);
  font-variant-numeric: tabular-nums;
}

.marco {
  position: relative;
}
.pista {
  display: flex;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  scrollbar-width: none;
  border-radius: 14px;
}
.pista::-webkit-scrollbar {
  display: none;
}
.slide {
  flex: 0 0 100%;
  scroll-snap-align: start;
  display: grid;
  grid-template-columns: minmax(0, 0.9fr) minmax(0, 1.1fr);
  gap: 28px;
  align-items: center;
  box-sizing: border-box;
  padding: 8px 56px;
}

.imagen {
  position: relative;
  display: grid;
  place-items: center;
  height: 240px;
  border-radius: 16px;
  background: radial-gradient(circle at 50% 40%, rgba(124, 58, 237, 0.3), transparent 65%);
}
.imagen img {
  max-width: 90%;
  max-height: 100%;
  object-fit: contain;
}
.imagen img.banner {
  width: 100%;
  height: 100%;
  max-width: none;
  object-fit: cover;
  border-radius: 16px;
}
.placeholder {
  width: 120px;
  height: 120px;
}
.descuento {
  position: absolute;
  top: 8px;
  left: 8px;
  padding: 4px 12px;
  border-radius: 999px;
  background: var(--lime);
  color: var(--lime-ink);
  font-size: 14px;
  font-weight: 700;
}

.categoria {
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  color: var(--cyan);
}
h3 {
  margin: 6px 0 8px;
  font-family: var(--font-display);
  font-size: clamp(22px, 3vw, 30px);
  line-height: 1.15;
}
.desc {
  margin: 0 0 14px;
  color: var(--muted);
  font-size: 14px;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.precio {
  display: flex;
  align-items: baseline;
  gap: 12px;
  margin-bottom: 4px;
}
.precio strong {
  font-size: 32px;
}
.precio s {
  font-size: 16px;
  color: var(--muted);
}
.poco {
  margin: 0 0 12px;
  font-size: 12.5px;
  font-weight: 600;
  color: #fbbf24;
}
.acciones {
  display: flex;
  align-items: center;
  gap: 16px;
  margin-top: 12px;
  flex-wrap: wrap;
}
.btn {
  border: 0;
  border-radius: 12px;
  padding: 12px 22px;
  font-weight: 700;
  font-size: 15px;
  color: var(--lime-ink);
  background: var(--lime);
}
.btn:hover:not(:disabled) {
  filter: brightness(1.08);
}
.btn:disabled {
  background: #2a3652;
  color: #7f8bab;
  cursor: not-allowed;
}
.ver {
  color: var(--cyan);
  font-size: 14px;
  font-weight: 600;
  text-decoration: none;
}
.ver:hover {
  text-decoration: underline;
}

.flecha {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  z-index: 2;
  width: 40px;
  height: 40px;
  border: 1px solid var(--line);
  border-radius: 50%;
  background: var(--surface);
  color: var(--text);
  font-size: 22px;
  line-height: 1;
}
.flecha:hover {
  border-color: var(--lime);
}
.flecha.izq {
  left: 6px;
}
.flecha.der {
  right: 6px;
}

.puntos {
  display: flex;
  justify-content: center;
  gap: 8px;
  margin-top: 14px;
}
.puntos button {
  width: 10px;
  height: 10px;
  padding: 0;
  border: 0;
  border-radius: 999px;
  background: var(--line);
  transition: width 0.2s ease, background 0.2s ease;
}
.puntos button.activo {
  width: 26px;
  background: var(--lime);
}

.btn:focus-visible,
.ver:focus-visible,
.flecha:focus-visible,
.puntos button:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}

@media (max-width: 760px) {
  .slide {
    grid-template-columns: 1fr;
    gap: 14px;
    padding: 4px 12px 4px;
  }
  .imagen {
    height: 190px;
  }
  .flecha {
    display: none; /* en el celular se desliza con el dedo */
  }
}
</style>