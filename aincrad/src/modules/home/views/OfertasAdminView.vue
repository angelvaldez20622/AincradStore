<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, reactive, ref } from 'vue'
import { storeToRefs } from 'pinia'
import { useOfertasStore, type OfertaAdmin } from '@/store/ofertas'
import { useProductosStore } from '@/store/productos'
import { imagenOptimizada } from '@/utils/imagenes'
import { mxn } from '@/utils/utils'

const DIAS = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo']
const hoy = (new Date().getDay() + 6) % 7 // getDay(): 0 = domingo; aquí 0 = lunes
const TIPOS = ['image/jpeg', 'image/png', 'image/webp']
const MAX_BYTES = 5 * 1024 * 1024

const store = useOfertasStore()
const productosStore = useProductosStore()
const { Lista: ofertas } = storeToRefs(store)
const { ListadoProductos: productos } = storeToRefs(productosStore)

const diaActivo = ref(hoy)
const cargando = ref(true)
const error = ref('')
const aviso = ref('')

const formAbierto = ref(false)
const guardando = ref(false)
const editandoId = ref<number | null>(null)
const archivo = ref<File | null>(null)
const vistaArchivo = ref('')
const imagenActual = ref<string | null>(null)
const quitarActual = ref(false)

const form = reactive({
  diaSemana: hoy,
  idProducto: 0,
  porcentaje: 10 as number | '',
  orden: 0,
  activo: true,
})

const delDia = computed(() => ofertas.value.filter((o) => o.diaSemana === diaActivo.value))
const cuantas = (dia: number) => ofertas.value.filter((o) => o.diaSemana === dia).length

const productoElegido = computed(() => productos.value.find((p) => p.id === form.idProducto))
const precioVista = computed(() => {
  const p = productoElegido.value
  if (!p || form.porcentaje === '') return null
  return Math.round(p.precio * (1 - Number(form.porcentaje) / 100) * 100) / 100
})

const imagenFormulario = computed(() => vistaArchivo.value || (quitarActual.value ? null : imagenActual.value))

function liberarVista() {
  if (vistaArchivo.value) URL.revokeObjectURL(vistaArchivo.value)
  vistaArchivo.value = ''
}

async function cargar() {
  cargando.value = true
  error.value = ''
  const [a] = await Promise.all([store.listar(), productosStore.getListadoProductos({})])
  if (!a.status) error.value = a.message || 'No se pudieron cargar las ofertas.'
  cargando.value = false
}

function abrirNueva() {
  editandoId.value = null
  form.diaSemana = diaActivo.value
  form.idProducto = 0
  form.porcentaje = 10
  form.orden = delDia.value.length
  form.activo = true
  imagenActual.value = null
  quitarActual.value = false
  archivo.value = null
  liberarVista()
  error.value = ''
  aviso.value = ''
  formAbierto.value = true
}

function abrirEdicion(o: OfertaAdmin) {
  editandoId.value = o.id
  form.diaSemana = o.diaSemana
  form.idProducto = o.idProducto
  form.porcentaje = o.porcentaje
  form.orden = o.orden
  form.activo = o.activo === 1
  imagenActual.value = o.imagenUrl
  quitarActual.value = false
  archivo.value = null
  liberarVista()
  error.value = ''
  aviso.value = ''
  formAbierto.value = true
}

function cerrarFormulario() {
  formAbierto.value = false
  liberarVista()
  archivo.value = null
}

function alElegirArchivo(e: Event) {
  const input = e.target as HTMLInputElement
  const f = input.files?.[0]
  input.value = ''
  if (!f) return
  if (!TIPOS.includes(f.type)) return (error.value = 'La imagen debe ser JPG, PNG o WebP.')
  if (f.size > MAX_BYTES) return (error.value = 'La imagen debe pesar 5 MB o menos.')
  error.value = ''
  liberarVista()
  archivo.value = f
  vistaArchivo.value = URL.createObjectURL(f)
  quitarActual.value = false
}

function quitarImagenFormulario() {
  liberarVista()
  archivo.value = null
  quitarActual.value = true
}

function validar(): string {
  if (!form.idProducto) return 'Elige un producto.'
  const pct = Number(form.porcentaje)
  if (form.porcentaje === '' || !(pct >= 1 && pct <= 70)) return 'El descuento debe estar entre 1 % y 70 %.'
  return ''
}

async function guardar() {
  error.value = validar()
  aviso.value = ''
  if (error.value) return

  guardando.value = true
  const resp = await store.guardar(
    {
      diaSemana: form.diaSemana,
      idProducto: form.idProducto,
      porcentaje: Number(form.porcentaje),
      orden: Number(form.orden) || 0,
      activo: form.activo,
    },
    editandoId.value ?? undefined,
  )
  if (!resp.status) {
    guardando.value = false
    error.value = resp.message || 'No se pudo guardar la oferta.'
    return
  }

  const id = editandoId.value ?? (resp.data.id as number)

  if (archivo.value) {
    const img = await store.subirImagen(id, archivo.value)
    if (!img.status) {
      // La oferta ya existe; se queda abierta en modo edición para reintentar solo la imagen
      editandoId.value = id
      guardando.value = false
      error.value = `La oferta se guardó, pero la imagen falló: ${img.message || 'intenta de nuevo'}`
      await store.listar()
      return
    }
  } else if (quitarActual.value && editandoId.value) {
    await store.quitarImagen(id)
  }

  guardando.value = false
  diaActivo.value = form.diaSemana
  cerrarFormulario()
  aviso.value = 'Oferta guardada.'
  await store.listar()
}

async function eliminar(o: OfertaAdmin) {
  if (!window.confirm(`¿Quitar la oferta de "${o.producto}" del ${DIAS[o.diaSemana]}?`)) return
  error.value = ''
  aviso.value = ''
  const r = await store.eliminar(o.id)
  if (!r.status) return (error.value = r.message || 'No se pudo eliminar la oferta.')
  aviso.value = 'Oferta eliminada.'
  await store.listar()
}

async function alternarActiva(o: OfertaAdmin) {
  error.value = ''
  const r = await store.guardar(
    { diaSemana: o.diaSemana, idProducto: o.idProducto, porcentaje: o.porcentaje, orden: o.orden, activo: o.activo !== 1 },
    o.id,
  )
  if (!r.status) return (error.value = r.message || 'No se pudo cambiar el estado.')
  await store.listar()
}

onMounted(cargar)
onBeforeUnmount(liberarVista)
</script>

<template>
  <main class="page">
    <div class="encabezado">
      <div>
        <h1>Ofertas del día</h1>
        <p class="lead">Elige qué productos salen en el carrusel de cada día y con qué descuento.</p>
      </div>
      <button type="button" class="btn" @click="abrirNueva">Nueva oferta</button>
    </div>

    <p v-if="error && !formAbierto" class="aviso error" role="alert">{{ error }}</p>
    <p v-if="aviso" class="aviso ok" role="status">{{ aviso }}</p>

    <nav class="dias" aria-label="Día de la semana">
      <button
        v-for="(nombre, i) in DIAS"
        :key="nombre"
        type="button"
        class="dia"
        :class="{ activo: diaActivo === i }"
        @click="diaActivo = i"
      >
        {{ nombre }}
        <span class="cuenta">{{ cuantas(i) }}</span>
        <small v-if="i === hoy" class="hoy">Hoy</small>
      </button>
    </nav>

    <p v-if="cargando" class="aviso">Cargando…</p>

    <p v-else-if="delDia.length === 0" class="aviso">
      No hay ofertas el {{ DIAS[diaActivo].toLowerCase() }}. Agrega la primera con "Nueva oferta".
    </p>

    <ul v-else class="lista">
      <li v-for="o in delDia" :key="o.id" class="item" :class="{ pausada: o.activo !== 1 }">
        <div class="miniatura">
          <img
            v-if="o.imagenUrl || o.productoImagen"
            :src="imagenOptimizada((o.imagenUrl || o.productoImagen)!, 240)"
            :alt="o.producto"
            loading="lazy"
          />
          <span v-else aria-hidden="true">🎮</span>
          <small v-if="o.imagenUrl" class="etiqueta-img">Banner propio</small>
        </div>

        <div class="datos">
          <strong>{{ o.producto }}</strong>
          <span class="meta">
            −{{ o.porcentaje }} % · {{ mxn.format(o.precioConOferta) }}
            <s>{{ mxn.format(o.precio) }}</s>
          </span>
          <span class="meta">Stock: {{ o.stock }} · Posición {{ o.orden + 1 }}</span>
          <span v-if="o.stock <= 0" class="alerta">Sin existencias: no se muestra en el carrusel</span>
        </div>

        <div class="acciones">
          <button type="button" class="estado" :class="{ on: o.activo === 1 }" @click="alternarActiva(o)">
            {{ o.activo === 1 ? 'Activa' : 'Pausada' }}
          </button>
          <button type="button" class="editar" @click="abrirEdicion(o)">Editar</button>
          <button type="button" class="eliminar" @click="eliminar(o)">Eliminar</button>
        </div>
      </li>
    </ul>

    <!-- Formulario -->
    <div v-if="formAbierto" class="fondo" @click.self="cerrarFormulario">
      <form class="panel" role="dialog" aria-label="Oferta" @submit.prevent="guardar">
        <h2>{{ editandoId ? 'Editar oferta' : 'Nueva oferta' }}</h2>

        <label>
          Producto
          <select v-model.number="form.idProducto">
            <option :value="0" disabled>Elige un producto…</option>
            <option v-for="p in productos" :key="p.id" :value="p.id">{{ p.nombre }} — {{ mxn.format(p.precio) }}</option>
          </select>
        </label>

        <div class="fila">
          <label>
            Día
            <select v-model.number="form.diaSemana">
              <option v-for="(nombre, i) in DIAS" :key="nombre" :value="i">{{ nombre }}</option>
            </select>
          </label>
          <label>
            Descuento (%)
            <input v-model.number="form.porcentaje" type="number" min="1" max="70" step="1" />
          </label>
          <label>
            Posición
            <input v-model.number="form.orden" type="number" min="0" max="50" step="1" />
          </label>
        </div>

        <p v-if="precioVista !== null" class="vista">
          Se vendería a <strong>{{ mxn.format(precioVista) }}</strong>
          <s v-if="productoElegido">{{ mxn.format(productoElegido.precio) }}</s>
        </p>
        <p v-if="Number(form.porcentaje) > 20" class="margen">
          Descuento alto: revisa que tu margen lo soporte antes de publicarlo.
        </p>

        <div class="imagen-bloque">
          <span class="etiqueta">Imagen de la oferta <small>Opcional · si no pones una, se usa la foto del producto</small></span>
          <div class="previa">
            <img v-if="imagenFormulario" :src="vistaArchivo ? imagenFormulario : imagenOptimizada(imagenFormulario, 480)" alt="Vista previa" />
            <span v-else>Sin imagen propia</span>
          </div>
          <div class="botones-imagen">
            <label class="subir">
              {{ imagenFormulario ? 'Cambiar imagen' : 'Elegir imagen' }}
              <input type="file" accept="image/jpeg,image/png,image/webp" @change="alElegirArchivo" />
            </label>
            <button v-if="imagenFormulario" type="button" class="quitar" @click="quitarImagenFormulario">Quitar imagen</button>
          </div>
          <small class="ayuda">JPG, PNG o WebP de 5 MB o menos. Funciona mejor en formato horizontal (2:1).</small>
        </div>

        <label class="check"><input v-model="form.activo" type="checkbox" /> Oferta activa</label>

        <p v-if="error" class="aviso error" role="alert">{{ error }}</p>

        <div class="pie">
          <button type="button" class="cancelar" @click="cerrarFormulario">Cancelar</button>
          <button type="submit" class="btn" :disabled="guardando">{{ guardando ? 'Guardando…' : 'Guardar' }}</button>
        </div>
      </form>
    </div>
  </main>
</template>

<style scoped>
.page { max-width: 960px; margin: 0 auto; padding: 28px 20px 64px; color: var(--text); }
.encabezado { display: flex; justify-content: space-between; align-items: flex-start; gap: 12px; flex-wrap: wrap; margin-bottom: 20px; }
h1 { margin: 0 0 4px; font-family: var(--font-display); font-size: clamp(26px, 3.5vw, 34px); }
.lead { margin: 0; color: var(--muted); font-size: 14px; }
.btn { border: 0; border-radius: 10px; padding: 10px 18px; font-weight: 700; font-size: 14px; background: var(--lime); color: var(--lime-ink); cursor: pointer; }
.btn:disabled { opacity: 0.6; cursor: wait; }

.aviso { color: var(--muted); font-size: 14px; }
.aviso.error { color: #fca5a5; background: rgba(239, 68, 68, 0.1); border: 1px solid rgba(239, 68, 68, 0.3); border-radius: 10px; padding: 10px 12px; }
.aviso.ok { color: var(--lime); }

.dias { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 20px; }
.dia { position: relative; display: inline-flex; align-items: center; gap: 8px; background: transparent; color: var(--muted); border: 1px solid var(--line); border-radius: 999px; padding: 7px 14px; font-size: 13.5px; font-weight: 600; cursor: pointer; }
.dia:hover { color: var(--text); }
.dia.activo { background: var(--lime); color: var(--lime-ink); border-color: var(--lime); }
.cuenta { background: rgba(0, 0, 0, 0.25); border-radius: 999px; padding: 1px 8px; font-size: 11px; }
.hoy { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.06em; color: var(--cyan); }
.dia.activo .hoy { color: var(--lime-ink); }

.lista { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 12px; }
.item { display: grid; grid-template-columns: 110px 1fr auto; gap: 16px; align-items: center; background: var(--surface); border: 1px solid var(--line); border-radius: 14px; padding: 12px 16px; }
.item.pausada { opacity: 0.6; }
.miniatura { position: relative; display: grid; place-items: center; width: 110px; height: 70px; background: var(--bg); border-radius: 10px; overflow: hidden; font-size: 28px; }
.miniatura img { width: 100%; height: 100%; object-fit: cover; }
.etiqueta-img { position: absolute; bottom: 4px; left: 4px; background: var(--lime); color: var(--lime-ink); border-radius: 6px; padding: 1px 6px; font-size: 10px; font-weight: 700; }
.datos { display: flex; flex-direction: column; gap: 2px; min-width: 0; }
.datos strong { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.meta { font-size: 12.5px; color: var(--muted); }
.meta s { margin-left: 4px; }
.alerta { font-size: 12px; color: #fbbf24; }
.acciones { display: flex; gap: 8px; flex-wrap: wrap; justify-content: flex-end; }
.estado, .editar, .eliminar { border-radius: 8px; padding: 8px 14px; font-size: 13px; font-weight: 600; cursor: pointer; }
.estado { background: transparent; color: var(--muted); border: 1px solid var(--line); }
.estado.on { color: var(--lime); border-color: rgba(190, 242, 100, 0.4); }
.editar { background: var(--surface-2); color: var(--text); border: 1px solid var(--line); }
.eliminar { background: transparent; color: #fca5a5; border: 1px solid rgba(239, 68, 68, 0.4); }

.fondo { position: fixed; inset: 0; z-index: 40; display: grid; place-items: center; padding: 16px; background: rgba(3, 6, 14, 0.7); overflow-y: auto; }
.panel { width: min(560px, 100%); display: flex; flex-direction: column; gap: 14px; background: var(--surface); border: 1px solid var(--line); border-radius: 16px; padding: 22px; }
.panel h2 { margin: 0; font-family: var(--font-display); font-size: 22px; }
.panel label { display: flex; flex-direction: column; gap: 6px; font-size: 13px; color: var(--muted); }
.panel select, .panel input:not([type='checkbox']):not([type='file']) { padding: 10px 12px; border-radius: 8px; border: 1px solid var(--line); background: var(--bg); color: var(--text); font-size: 14px; }
.fila { display: grid; grid-template-columns: 1.4fr 1fr 0.8fr; gap: 10px; }
.vista { margin: 0; font-size: 14px; }
.vista strong { color: var(--lime); font-size: 18px; }
.vista s { margin-left: 8px; color: var(--muted); }
.margen { margin: 0; font-size: 12.5px; color: #fbbf24; }

.imagen-bloque { display: flex; flex-direction: column; gap: 8px; }
.etiqueta { font-size: 13px; color: var(--muted); }
.etiqueta small, .ayuda { color: var(--muted); font-size: 11.5px; }
.previa { display: grid; place-items: center; height: 160px; background: var(--bg); border: 1px dashed var(--line); border-radius: 12px; overflow: hidden; color: var(--muted); font-size: 13px; }
.previa img { width: 100%; height: 100%; object-fit: cover; }
.botones-imagen { display: flex; gap: 10px; align-items: center; }
.subir { position: relative; display: inline-block; background: var(--surface-2); color: var(--text) !important; border: 1px solid var(--line); border-radius: 8px; padding: 8px 14px; font-size: 13px; font-weight: 600; cursor: pointer; }
.subir input { position: absolute; inset: 0; opacity: 0; cursor: pointer; }
.quitar { background: transparent; border: 0; color: #fca5a5; font-size: 13px; cursor: pointer; }
.check { flex-direction: row !important; align-items: center; gap: 8px !important; color: var(--text) !important; }

.pie { display: flex; justify-content: flex-end; gap: 10px; margin-top: 4px; }
.cancelar { background: transparent; border: 0; color: var(--muted); font-size: 14px; cursor: pointer; }

button:focus-visible, select:focus-visible, input:focus-visible, .subir:focus-within { outline: 2px solid var(--cyan); outline-offset: 2px; }

@media (max-width: 680px) {
  .item { grid-template-columns: 90px 1fr; }
  .miniatura { width: 90px; }
  .acciones { grid-column: 1 / -1; justify-content: flex-start; }
  .fila { grid-template-columns: 1fr; }
}
</style>