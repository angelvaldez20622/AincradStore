<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { storeToRefs } from 'pinia'
import ProductCard from '@/modules/home/components/ProductCard.vue'
import { useProductosStore } from '@/store/productos'
import { useCarritoStore } from '@/store/carrito'
import { imagenOptimizada } from '@/utils/imagenes'
import { mxn, enOferta, precioFinal, porcentajeDescuento } from '@/utils/utils'
import Estrellas from '@/modules/home/components/Estrellas.vue'
import ResenasProducto from '@/modules/home/components/ResenasProducto.vue'

const route = useRoute()
const productosStore = useProductosStore()
const carrito = useCarritoStore()
const { Producto: producto, Relacionados: relacionados } = storeToRefs(productosStore)

const cargando = ref(true)
const error = ref('')
const cantidad = ref(1)
const imagenActiva = ref(0)

const agotado = computed(() => producto.value.stock <= 0)

const descuento = computed(() => porcentajeDescuento(producto.value))

const imagenes = computed(() => {
  const lista = producto.value.imagenes ?? []
  if (lista.length) return lista.map((i) => i.url)
  return producto.value.imagenUrl ? [producto.value.imagenUrl] : []
})

const disponibilidad = computed(() => {
  const stock = producto.value.stock
  if (stock <= 0) return 'Agotado'
  if (stock <= 5) return `Últimas ${stock} piezas`
  return 'En stock'
})

const caracteristicas = computed(() =>
  (producto.value.caracteristicas ?? '')
    .split(/,\s*/)
    .map((c) => c.trim().replace(/\.$/, ''))
    .filter(Boolean)
    .map((c) => c.charAt(0).toUpperCase() + c.slice(1)),
)

function cambiarCantidad(delta: number) {
  const nueva = cantidad.value + delta
  if (nueva >= 1 && nueva <= producto.value.stock) cantidad.value = nueva
}

function actualizarResumen(promedio: number, total: number) {
  producto.value.calificacionPromedio = promedio
  producto.value.totalResenas = total
}

function irAResenas() {
  document.getElementById('resenas')?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}

async function cargar() {
  if (!route.params.id) return
  const id = Number(route.params.id)

  cargando.value = true
  error.value = ''
  cantidad.value = 1
  imagenActiva.value = 0

  const resp = await productosStore.getProducto(id)
  cargando.value = false

  if (!resp.status) {
    error.value =
      resp.status_code === 404
        ? 'Este producto no existe o ya no está disponible.'
        : 'No se pudo cargar el producto. Verifica que la API esté encendida.'
    return
  }
  productosStore.getRelacionados(producto.value.idCategoria, id)
}

// También se ejecuta al pasar de un producto a otro (ej. desde "Más en ...")
watch(() => route.params.id, cargar, { immediate: true })
</script>

<template>
  <main class="pagina">
    <RouterLink class="volver" :to="{ name: 'home' }">← Volver a la tienda</RouterLink>

    <div v-if="cargando" class="detalle" role="status" aria-label="Cargando producto">
      <div class="skeleton sk-detalle"></div>
      <div class="skeleton sk-detalle"></div>
    </div>
    <p v-else-if="error" class="aviso error" role="alert">{{ error }}</p>

    <template v-else>
      <article class="detalle">
        <div class="galeria-bloque anim-fade">
          <div class="galeria">
            <img
              v-if="imagenes.length"
              :key="imagenActiva"
              class="anim-fade"
              :src="imagenOptimizada(imagenes[imagenActiva], 900)"
              :alt="producto.nombre"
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
            <span v-if="enOferta(producto)" class="oferta">-{{ descuento }}%</span>
          </div>

          <div v-if="imagenes.length > 1" class="miniaturas">
            <button
              v-for="(url, i) in imagenes"
              :key="url"
              type="button"
              :class="{ activa: i === imagenActiva }"
              :aria-label="`Ver imagen ${i + 1}`"
              @click="imagenActiva = i"
            >
              <img :src="imagenOptimizada(url, 160)" alt="" loading="lazy" />
            </button>
          </div>
        </div>

        <div class="info anim-subir">
          <span class="badge" :class="producto.condicion.toLowerCase()">{{ producto.condicion }}</span>
          <h1>{{ producto.nombre }}</h1>
          <div class="valoracion">
            <Estrellas :valor="producto.calificacionPromedio" :total="producto.totalResenas" />
            <button type="button" class="ver-resenas btn-texto cyan" @click="irAResenas">Ver opiniones</button>
            <span class="vendidos">{{ producto.ventas }} {{ producto.ventas === 1 ? 'vendido' : 'vendidos' }}</span>
          </div>
          <p v-if="producto.plataformas" class="plataformas">Disponible para: {{ producto.plataformas }}</p>

          <div class="precio">
            <template v-if="enOferta(producto)">
              <strong>{{ mxn.format(precioFinal(producto)) }}</strong>
              <s>{{ mxn.format(producto.precio) }}</s>
            </template>
            <strong v-else>{{ mxn.format(producto.precio) }}</strong>
          </div>
          <p class="iva">Precio final, IVA incluido</p>

          <p class="stock" :class="{ agotado }">{{ disponibilidad }}</p>

          <div class="compra">
            <div class="cantidad" aria-label="Cantidad">
              <button type="button" aria-label="Quitar uno" :disabled="agotado || cantidad <= 1" @click="cambiarCantidad(-1)">−</button>
              <span>{{ cantidad }}</span>
              <button type="button" aria-label="Agregar uno" :disabled="agotado || cantidad >= producto.stock" @click="cambiarCantidad(1)">+</button>
            </div>
            <button type="button" class="btn-lima btn-bloque btn-grande" :disabled="agotado" @click="carrito.agregar(producto, cantidad)">
              {{ agotado ? 'Agotado' : 'Agregar al carrito' }}
            </button>
          </div>

          <section class="bloque">
            <h2 class="etiqueta-seccion">Descripción</h2>
            <p>{{ producto.descripcion }}</p>
          </section>

          <section v-if="caracteristicas.length" class="bloque">
            <h2 class="etiqueta-seccion">Características</h2>
            <ul>
              <li v-for="c in caracteristicas" :key="c">{{ c }}</li>
            </ul>
          </section>

          <section class="bloque">
            <h2 class="etiqueta-seccion">Ficha técnica</h2>
            <dl class="ficha">
              <dt>Condición</dt>
              <dd>{{ producto.condicion }}</dd>
              <template v-if="producto.conectividad">
                <dt>Conectividad</dt>
                <dd>{{ producto.conectividad }}</dd>
              </template>
              <template v-if="producto.plataformas">
                <dt>Plataformas</dt>
                <dd>{{ producto.plataformas }}</dd>
              </template>
              <dt>Categoría</dt>
              <dd>{{ producto.categoria }}</dd>
            </dl>
          </section>
        </div>
      </article>

      <ResenasProducto :id-producto="producto.id" @resumen="actualizarResumen" />

      <section v-if="relacionados.length" class="relacionados">
        <h2>Más en {{ producto.categoria }}</h2>
        <div class="grid">
          <ProductCard
            v-for="(p, i) in relacionados"
            :key="p.id"
            :producto="p"
            :indice="i"
            @agregar="carrito.agregar($event)"
          />
        </div>
      </section>
    </template>
  </main>
</template>

<style scoped>
.detalle {
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 1.1fr);
  gap: 40px;
  align-items: start;
}
.sk-detalle {
  height: 420px;
  border-radius: 20px;
}

.galeria {
  position: relative;
  display: grid;
  place-items: center;
  min-height: 360px;
  background:
    radial-gradient(circle at 50% 40%, rgba(124, 58, 237, 0.25), transparent 65%),
    linear-gradient(180deg, #15213b 0%, #0f1830 100%);
  border: 1px solid var(--line);
  border-radius: 20px;
  overflow: hidden;
}
.galeria img {
  max-width: 85%;
  max-height: 420px;
  object-fit: contain;
}
.placeholder {
  width: 140px;
  height: 140px;
}
.oferta {
  position: absolute;
  top: 16px;
  right: 16px;
  background: var(--lime);
  color: var(--lime-ink);
  font-size: 13px;
  font-weight: 700;
  padding: 4px 12px;
  border-radius: 999px;
  animation: latido 2s ease-in-out infinite;
}

.miniaturas {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-top: 12px;
}
.miniaturas button {
  width: 72px;
  height: 72px;
  padding: 0;
  overflow: hidden;
  background: var(--surface);
  border: 2px solid var(--line);
  border-radius: 10px;
  transition: border-color 0.2s ease, transform 0.2s ease;
}
.miniaturas button:hover {
  transform: translateY(-3px);
}
.miniaturas button.activa {
  border-color: var(--lime);
}
.miniaturas img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.badge {
  margin-bottom: 12px;
}

h1 {
  margin: 0 0 8px;
  font-family: var(--font-display);
  font-size: clamp(26px, 3.5vw, 36px);
  font-weight: 700;
  line-height: 1.15;
}
.plataformas {
  margin: 0 0 16px;
  color: var(--muted);
  font-size: 14px;
}

.precio {
  display: flex;
  align-items: baseline;
  gap: 12px;
}
.precio strong {
  font-size: 34px;
  font-weight: 700;
}
.precio s {
  font-size: 18px;
  color: var(--muted);
}
.iva {
  margin: 2px 0 14px;
  font-size: 12px;
  color: var(--muted);
}
.stock {
  margin: 0 0 18px;
  font-size: 13px;
  font-weight: 600;
  color: var(--lime);
}
.stock.agotado {
  color: #fca5a5;
}

.compra {
  display: flex;
  gap: 12px;
  margin-bottom: 28px;
}
.cantidad {
  display: flex;
  align-items: center;
  gap: 4px;
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 12px;
  padding: 4px;
}
.cantidad button {
  width: 36px;
  height: 36px;
  border: 0;
  border-radius: 8px;
  background: var(--surface-2);
  color: var(--text);
  font-size: 18px;
  transition: background 0.2s ease, transform 0.15s ease;
}
.cantidad button:hover:not(:disabled) {
  background: var(--line);
}
.cantidad button:active:not(:disabled) {
  transform: scale(0.9);
}
.cantidad button:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
.cantidad span {
  min-width: 36px;
  text-align: center;
  font-weight: 700;
}

.bloque {
  padding-top: 18px;
  margin-top: 18px;
  border-top: 1px solid var(--line);
}
.bloque p {
  margin: 0;
  color: #c3cce0;
  font-size: 14.5px;
}
.bloque ul {
  margin: 0;
  padding-left: 18px;
  color: #c3cce0;
  font-size: 14.5px;
}
.bloque li {
  margin-bottom: 4px;
}
.ficha {
  display: grid;
  grid-template-columns: max-content 1fr;
  gap: 8px 24px;
  margin: 0;
  font-size: 14px;
}
.ficha dt {
  color: var(--muted);
}
.ficha dd {
  margin: 0;
}

.relacionados {
  margin-top: 56px;
}
.relacionados h2 {
  margin: 0 0 18px;
  font-family: var(--font-display);
  font-size: 24px;
}
.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(230px, 1fr));
  gap: 18px;
}

.valoracion {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 14px;
  margin: 0 0 14px;
  font-size: 13.5px;
}
.ver-resenas {
  font-size: 13.5px;
}
.vendidos {
  color: var(--muted);
}

@media (max-width: 760px) {
  .detalle {
    grid-template-columns: 1fr;
    gap: 24px;
  }
  .galeria {
    min-height: 260px;
  }
}
</style>
