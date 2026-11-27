<script setup lang="ts">
import { computed, onBeforeUnmount, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { storeToRefs } from 'pinia'
import { useAuthStore } from '@/store/auth'
import { useProductosStore, type ProductoGuardar } from '@/store/productos'
import { imagenOptimizada } from '@/utils/imagenes'

const MAX_IMAGENES = 6
const MAX_BYTES = 5 * 1024 * 1024
const TIPOS = ['image/jpeg', 'image/png', 'image/webp']

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const store = useProductosStore()
const { Categorias: categorias, Plataformas: plataformas, Producto: producto } = storeToRefs(store)

const id = computed(() => (route.params.id ? Number(route.params.id) : null))
const esEdicion = computed(() => id.value !== null)

const form = reactive({
  nombre: '',
  descripcion: '',
  caracteristicas: '',
  idCategoria: 0,
  condicion: 'Nuevo' as 'Nuevo' | 'Original' | 'Reconstruido',
  conectividad: '',
  precio: '' as number | '',
  precioOferta: '' as number | '',
  ofertaHasta: '', // formato datetime-local: 2026-11-30T23:59
  stock: 0 as number | '',
  plataformas: [] as number[],
})

const nuevos = ref<{ archivo: File; vista: string }[]>([])
const cargando = ref(true)
const bloqueado = ref(false)
const guardando = ref(false)
const error = ref('')

const existentes = computed(() => (esEdicion.value ? (producto.value.imagenes ?? []) : []))
const totalImagenes = computed(() => existentes.value.length + nuevos.value.length)

function liberarVistas() {
  nuevos.value.forEach((n) => URL.revokeObjectURL(n.vista))
  nuevos.value = []
}

async function cargar() {
  cargando.value = true
  bloqueado.value = false
  error.value = ''
  liberarVistas()

  await Promise.all([store.getCategorias(), store.getPlataformas()])

  if (!esEdicion.value) {
    form.nombre = ''
    form.descripcion = ''
    form.caracteristicas = ''
    form.idCategoria = categorias.value[0]?.id ?? 0
    form.condicion = 'Nuevo'
    form.conectividad = ''
    form.precio = ''
    form.precioOferta = ''
    form.ofertaHasta = ''
    form.stock = 0
    form.plataformas = []
    cargando.value = false
    return
  }

  const resp = await store.getProducto(id.value!)
  if (!resp.status) {
    bloqueado.value = true
    error.value = resp.message || 'No se pudo cargar el artículo.'
    cargando.value = false
    return
  }

  const esAdmin = auth.usuario?.rol === 'admin'
  if (!esAdmin && producto.value.idVendedor !== auth.usuario?.id) {
    bloqueado.value = true
    error.value = 'No tienes permiso para editar este artículo.'
    cargando.value = false
    return
  }

  const p = producto.value
  form.nombre = p.nombre
  form.descripcion = p.descripcion
  form.caracteristicas = p.caracteristicas ?? ''
  form.idCategoria = p.idCategoria
  form.condicion = p.condicion
  form.conectividad = p.conectividad ?? ''
  form.precio = p.precio
  form.precioOferta = p.precioOferta ?? ''
  form.ofertaHasta = p.ofertaHasta ? p.ofertaHasta.slice(0, 16) : ''
  form.stock = p.stock
  const nombres = (p.plataformas ?? '').split(', ')
  form.plataformas = plataformas.value.filter((pl) => nombres.includes(pl.nombre)).map((pl) => pl.id)
  cargando.value = false
}

// Se vuelve a cargar al pasar de "nuevo" a "editar" (comparten la misma vista)
watch(
  () => route.fullPath,
  () => {
    if (route.name === 'articulo-nuevo' || route.name === 'articulo-editar') cargar()
  },
  { immediate: true },
)

onBeforeUnmount(liberarVistas)

function alElegirArchivos(e: Event) {
  const input = e.target as HTMLInputElement
  const lista = Array.from(input.files ?? [])
  input.value = ''
  error.value = ''

  for (const archivo of lista) {
    if (!TIPOS.includes(archivo.type)) {
      error.value = `${archivo.name}: solo se permiten imágenes JPG, PNG o WebP.`
      continue
    }
    if (archivo.size > MAX_BYTES) {
      error.value = `${archivo.name}: pesa más de 5 MB.`
      continue
    }
    if (totalImagenes.value >= MAX_IMAGENES) {
      error.value = `Máximo ${MAX_IMAGENES} imágenes por artículo.`
      break
    }
    nuevos.value.push({ archivo, vista: URL.createObjectURL(archivo) })
  }
}

function quitarNuevo(indice: number) {
  const [quitada] = nuevos.value.splice(indice, 1)
  if (quitada) URL.revokeObjectURL(quitada.vista)
}

async function quitarExistente(idImagen: number) {
  error.value = ''
  const resp = await store.eliminarImagen(idImagen)
  if (!resp.status) {
    error.value = resp.message || 'No se pudo quitar la imagen.'
    return
  }
  await store.getProducto(id.value!)
}

async function hacerPrincipal(idImagen: number) {
  error.value = ''
  const resp = await store.imagenPrincipal(idImagen)
  if (!resp.status) {
    error.value = resp.message || 'No se pudo cambiar la imagen principal.'
    return
  }
  await store.getProducto(id.value!)
}

function validar(): string {
  if (form.nombre.trim().length < 3) return 'Escribe el nombre del artículo.'
  if (form.descripcion.trim().length < 10) return 'La descripción debe tener al menos 10 caracteres.'
  if (!form.idCategoria) return 'Elige una categoría.'
  if (form.precio === '' || Number(form.precio) <= 0) return 'Escribe un precio válido.'
  if (form.precioOferta !== '' && Number(form.precioOferta) >= Number(form.precio))
    return 'El precio de oferta debe ser menor al precio normal.'
    if (form.ofertaHasta && form.precioOferta === '')
    return 'Escribe el precio de oferta o quita la fecha de fin.'
  if (form.ofertaHasta && new Date(form.ofertaHasta) <= new Date())
    return 'La oferta debe terminar en una fecha futura.'
  if (form.stock === '' || Number(form.stock) < 0 || !Number.isInteger(Number(form.stock)))
    return 'El stock debe ser un número entero de 0 o más.'
  return ''
}

async function guardar() {
  error.value = validar()
  if (error.value) return

  const datos: ProductoGuardar = {
    nombre: form.nombre.trim(),
    descripcion: form.descripcion.trim(),
    caracteristicas: form.caracteristicas.trim() || null,
    idCategoria: form.idCategoria,
    condicion: form.condicion,
    conectividad: form.conectividad.trim() || null,
    precio: Number(form.precio),
    precioOferta: form.precioOferta === '' ? null : Number(form.precioOferta),
    ofertaHasta: form.precioOferta === '' || !form.ofertaHasta ? null : form.ofertaHasta,
    stock: Number(form.stock),
    plataformas: form.plataformas,
  }

  guardando.value = true
  const resp = await store.guardarProducto(datos, id.value ?? undefined)
  if (!resp.status) {
    guardando.value = false
    error.value = resp.message || 'No se pudo guardar el artículo.'
    return
  }

  const idProducto = id.value ?? (resp.data as { id: number }).id

  if (nuevos.value.length) {
    const subida = await store.subirImagenes(idProducto, nuevos.value.map((n) => n.archivo))
    if (!subida.status) {
      guardando.value = false
      error.value = `El artículo se guardó, pero las imágenes fallaron: ${subida.message}`
      // Lleva a la pantalla de edición para que pueda reintentar con las imágenes
      if (!esEdicion.value) router.replace({ name: 'articulo-editar', params: { id: idProducto } })
      return
    }
  }

  guardando.value = false
  router.push({ name: 'mis-articulos' })
}
</script>

<template>
  <main class="page">
    <RouterLink class="volver" :to="{ name: 'mis-articulos' }">← Volver a los artículos</RouterLink>
    <h1>{{ esEdicion ? 'Editar artículo' : 'Agregar artículo' }}</h1>

    <p v-if="cargando" class="aviso">Cargando…</p>
    <p v-else-if="bloqueado" class="aviso error" role="alert">{{ error }}</p>

    <form v-else novalidate @submit.prevent="guardar">
      <label>
        Nombre
        <input v-model="form.nombre" type="text" maxlength="150" />
      </label>

      <label>
        Descripción
        <textarea v-model="form.descripcion" rows="3" maxlength="500"></textarea>
      </label>

      <label>
        Características <span class="ayuda">Sepáralas con comas</span>
        <textarea v-model="form.caracteristicas" rows="2" maxlength="500"></textarea>
      </label>

      <div class="fila">
        <label>
          Categoría
          <select v-model.number="form.idCategoria">
            <option v-for="c in categorias" :key="c.id" :value="c.id">{{ c.nombre }}</option>
          </select>
        </label>
        <label>
          Condición
          <select v-model="form.condicion">
            <option>Nuevo</option>
            <option>Original</option>
            <option>Reconstruido</option>
          </select>
        </label>
      </div>

      <div class="fila tres">
        <label>
          Precio (IVA incluido)
          <input v-model.number="form.precio" type="number" min="0" step="0.01" />
        </label>
        <label>
          Precio de oferta <span class="ayuda">Opcional</span>
          <input v-model.number="form.precioOferta" type="number" min="0" step="0.01" />
        </label>
        <label>
          Stock
          <input v-model.number="form.stock" type="number" min="0" step="1" />
        </label>
      </div>
      
      <div v-if="form.precioOferta !== ''" class="fila">
        <label>
          La oferta termina el <span class="ayuda">Opcional · sin fecha, dura hasta que la quites</span>
          <input v-model="form.ofertaHasta" type="datetime-local" />
        </label>
      </div>

      <label>
        Conectividad <span class="ayuda">Opcional. Ej.: Inalámbrico, Bluetooth</span>
        <input v-model="form.conectividad" type="text" maxlength="60" />
      </label>

      <fieldset>
        <legend>Plataformas</legend>
        <label v-for="p in plataformas" :key="p.id" class="check">
          <input v-model="form.plataformas" type="checkbox" :value="p.id" />
          {{ p.nombre }}
        </label>
      </fieldset>

      <fieldset>
        <legend>Imágenes ({{ totalImagenes }}/{{ MAX_IMAGENES }})</legend>
        <p class="ayuda">
          JPG, PNG o WebP, de 5 MB o menos. La primera es la que se muestra en la tienda.
        </p>

        <ul class="imagenes">
          <li v-for="(img, i) in existentes" :key="img.id" class="tile">
            <img :src="imagenOptimizada(img.url, 240)" alt="" />
            <span v-if="i === 0" class="etiqueta">Principal</span>
            <div class="tile-acciones">
              <button v-if="i !== 0" type="button" @click="hacerPrincipal(img.id)">Principal</button>
              <button type="button" class="quitar" @click="quitarExistente(img.id)">Quitar</button>
            </div>
          </li>

          <li v-for="(n, i) in nuevos" :key="n.vista" class="tile">
            <img :src="n.vista" alt="" />
            <span v-if="existentes.length === 0 && i === 0" class="etiqueta">Principal</span>
            <span v-else class="etiqueta nueva">Nueva</span>
            <div class="tile-acciones">
              <button type="button" class="quitar" @click="quitarNuevo(i)">Quitar</button>
            </div>
          </li>

          <li v-if="totalImagenes < MAX_IMAGENES" class="tile agregar">
            <label>
              <span>+ Agregar imágenes</span>
              <input type="file" accept="image/jpeg,image/png,image/webp" multiple @change="alElegirArchivos" />
            </label>
          </li>
        </ul>
      </fieldset>

      <p v-if="error" class="aviso error" role="alert">{{ error }}</p>

      <div class="botones">
        <button type="submit" class="btn" :disabled="guardando">
          {{ guardando ? 'Guardando…' : 'Guardar artículo' }}
        </button>
        <RouterLink class="cancelar" :to="{ name: 'mis-articulos' }">Cancelar</RouterLink>
      </div>
    </form>
  </main>
</template>

<style scoped>
.page {
  max-width: 760px;
  margin: 0 auto;
  padding: 24px 20px 64px;
}
.volver {
  display: inline-block;
  margin-bottom: 16px;
  color: var(--muted);
  font-size: 13.5px;
  font-weight: 600;
  text-decoration: none;
}
.volver:hover {
  color: var(--text);
}
h1 {
  margin: 0 0 20px;
  font-family: var(--font-display);
  font-size: clamp(26px, 3.5vw, 34px);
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

form {
  display: flex;
  flex-direction: column;
  gap: 16px;
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 16px;
  padding: 24px;
}
label {
  display: flex;
  flex-direction: column;
  gap: 6px;
  font-size: 13px;
  color: var(--muted);
}
.ayuda {
  font-size: 12px;
  font-weight: 400;
  color: var(--muted);
}
input[type='text'],
input[type='number'],
textarea,
select {
  background: var(--bg);
  border: 1px solid var(--line);
  border-radius: 10px;
  padding: 10px 12px;
  color: var(--text);
  font: inherit;
  outline: none;
}
textarea {
  resize: vertical;
}
input:focus,
textarea:focus,
select:focus {
  border-color: var(--violet);
}
.fila {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
}
.fila.tres {
  grid-template-columns: repeat(3, 1fr);
}

fieldset {
  margin: 0;
  padding: 14px 16px;
  border: 1px solid var(--line);
  border-radius: 12px;
}
legend {
  padding: 0 8px;
  font-size: 13px;
  font-weight: 700;
  color: var(--cyan);
}
.check {
  display: inline-flex;
  flex-direction: row;
  align-items: center;
  gap: 8px;
  margin: 0 18px 6px 0;
  color: var(--text);
  font-size: 14px;
}

.imagenes {
  list-style: none;
  margin: 12px 0 0;
  padding: 0;
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
  gap: 12px;
}
.tile {
  position: relative;
  aspect-ratio: 1;
  background: var(--bg);
  border: 1px solid var(--line);
  border-radius: 12px;
  overflow: hidden;
}
.tile img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.etiqueta {
  position: absolute;
  top: 8px;
  left: 8px;
  background: var(--lime);
  color: var(--lime-ink);
  font-size: 11px;
  font-weight: 700;
  padding: 2px 8px;
  border-radius: 999px;
}
.etiqueta.nueva {
  background: var(--cyan);
}
.tile-acciones {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 0;
  display: flex;
  gap: 6px;
  padding: 6px;
  background: linear-gradient(transparent, rgba(3, 6, 14, 0.85));
}
.tile-acciones button {
  flex: 1;
  border: 0;
  border-radius: 6px;
  padding: 5px 6px;
  font-size: 11.5px;
  font-weight: 600;
  background: var(--surface-2);
  color: var(--text);
}
.tile-acciones .quitar {
  color: #fca5a5;
}
.tile.agregar {
  display: grid;
  place-items: center;
  border-style: dashed;
}
.tile.agregar label {
  width: 100%;
  height: 100%;
  display: grid;
  place-items: center;
  cursor: pointer;
  color: var(--lime);
  font-weight: 600;
  font-size: 13px;
  text-align: center;
}
.tile.agregar input {
  display: none;
}
.tile.agregar:focus-within {
  outline: 2px solid var(--cyan);
}

.botones {
  display: flex;
  align-items: center;
  gap: 16px;
}
.btn {
  border: 0;
  border-radius: 10px;
  padding: 12px 24px;
  font-weight: 700;
  background: var(--lime);
  color: var(--lime-ink);
}
.btn:disabled {
  background: #2a3652;
  color: #7f8bab;
  cursor: wait;
}
.cancelar {
  color: var(--muted);
  font-size: 14px;
  text-decoration: none;
}
.btn:focus-visible,
.cancelar:focus-visible,
.tile-acciones button:focus-visible,
.volver:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}

@media (max-width: 640px) {
  .fila,
  .fila.tres {
    grid-template-columns: 1fr;
  }
}
</style>