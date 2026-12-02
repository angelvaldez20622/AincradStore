<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useAuthStore } from '@/store/auth'
import { useResenasStore, type MiResena, type Resena } from '@/store/resenas'
import { formatearFecha } from '@/utils/utils'
import Estrellas from '@/modules/home/components/Estrellas.vue'

const props = defineProps<{ idProducto: number }>()
const emit = defineEmits<{ resumen: [promedio: number, total: number] }>()

const auth = useAuthStore()
const store = useResenasStore()

const resenas = ref<Resena[]>([])
const distribucion = ref<number[]>([0, 0, 0, 0, 0])
const mia = ref<MiResena | null>(null)
const cargando = ref(true)
const enviando = ref(false)
const error = ref('')
const aviso = ref('')
const mostrar = ref(5)

const calificacion = ref(0)
const hover = ref(0)
const comentario = ref('')

const total = computed(() => resenas.value.length)
const promedio = computed(() =>
  total.value ? resenas.value.reduce((s, r) => s + r.calificacion, 0) / total.value : 0,
)
const visibles = computed(() => resenas.value.slice(0, mostrar.value))
const esAdmin = computed(() => auth.usuario?.rol === 'admin')
const ya = computed(() => mia.value?.id != null)

const porcentajeBarra = (n: number) => (total.value ? (n / total.value) * 100 : 0)
const inicial = (nombre: string) => (nombre || '?').trim().charAt(0).toUpperCase()

function precargarFormulario() {
  calificacion.value = mia.value?.calificacion ?? 0
  comentario.value = mia.value?.comentario ?? ''
}

async function cargar() {
  cargando.value = true
  error.value = ''

  const r = await store.listar(props.idProducto)
  if (r.status) {
    resenas.value = r.data.resenas
    distribucion.value = r.data.distribucion
  } else {
    error.value = r.message || 'No se pudieron cargar las reseñas.'
  }

  mia.value = null
  if (auth.autenticado) {
    const m = await store.mia(props.idProducto)
    if (m.status) mia.value = m.data as MiResena
  }
  precargarFormulario()
  cargando.value = false
}

async function enviar() {
  error.value = ''
  aviso.value = ''
  if (calificacion.value < 1) return (error.value = 'Elige de 1 a 5 estrellas.')
  if (comentario.value.length > 1000) return (error.value = 'El comentario puede tener hasta 1,000 caracteres.')

  enviando.value = true
  const r = await store.guardar(props.idProducto, calificacion.value, comentario.value)
  enviando.value = false

  if (!r.status) return (error.value = r.message || 'No se pudo guardar tu reseña.')
  aviso.value = ya.value ? 'Actualizamos tu reseña.' : '¡Gracias por tu opinión!'
  emit('resumen', Number(r.data.promedio), Number(r.data.total))
  await cargar()
}

async function eliminar(r: Resena) {
  const propia = r.esMia === 1
  if (!window.confirm(propia ? '¿Eliminar tu reseña?' : `¿Eliminar la reseña de ${r.autor}?`)) return
  error.value = ''
  aviso.value = ''
  const resp = await store.eliminar(r.id)
  if (!resp.status) return (error.value = resp.message || 'No se pudo eliminar la reseña.')
  emit('resumen', Number(resp.data.promedio), Number(resp.data.total))
  await cargar()
}

watch(() => props.idProducto, cargar)
// Al iniciar o cerrar sesión cambia qué reseñas son mías y si puedo calificar
watch(() => auth.token, cargar)
onMounted(cargar)
</script>

<template>
  <section id="resenas" class="resenas" aria-labelledby="titulo-resenas">
    <h2 id="titulo-resenas">Opiniones de clientes</h2>

    <p v-if="cargando" class="nota">Cargando opiniones…</p>

    <template v-else>
      <div class="resumen">
        <div class="promedio">
          <strong>{{ total ? promedio.toFixed(1) : '—' }}</strong>
          <Estrellas :valor="promedio" :total="total" />
          <span class="nota">{{ total }} {{ total === 1 ? 'reseña' : 'reseñas' }}</span>
        </div>

        <ul class="barras" aria-label="Reparto de calificaciones">
          <li v-for="n in [5, 4, 3, 2, 1]" :key="n">
            <span class="et">{{ n }} ★</span>
            <span class="pista"><span class="llena" :style="{ width: porcentajeBarra(distribucion[n - 1]) + '%' }"></span></span>
            <span class="cant">{{ distribucion[n - 1] }}</span>
          </li>
        </ul>
      </div>

      <!-- Formulario según el estado de la persona -->
      <div class="formulario caja">
        <template v-if="!auth.autenticado">
          <p>Inicia sesión para calificar los productos que compraste.</p>
          <button type="button" class="btn-secundario" @click="auth.abrirModal('login')">Iniciar sesión</button>
        </template>

        <p v-else-if="!mia?.compro" class="nota">
          Solo pueden calificar quienes ya compraron y pagaron este producto.
        </p>

        <form v-else @submit.prevent="enviar">
          <h3>{{ ya ? 'Tu reseña' : 'Califica este producto' }}</h3>

          <div class="estrellas-input" role="radiogroup" aria-label="Tu calificación" @mouseleave="hover = 0">
            <button
              v-for="n in 5"
              :key="n"
              type="button"
              role="radio"
              :aria-checked="calificacion === n"
              :aria-label="`${n} ${n === 1 ? 'estrella' : 'estrellas'}`"
              :class="{ llena: n <= (hover || calificacion) }"
              @mouseenter="hover = n"
              @click="calificacion = n"
            >
              ★
            </button>
          </div>

          <label class="campo">
            Comentario <small>Opcional</small>
            <textarea v-model="comentario" class="input" rows="4" maxlength="1000" placeholder="Cuéntanos qué te pareció"></textarea>
            <small class="contador">{{ comentario.length }}/1000</small>
          </label>

          <div class="acciones">
            <button type="submit" class="btn-lima" :disabled="enviando">
              {{ enviando ? 'Guardando…' : ya ? 'Actualizar reseña' : 'Publicar reseña' }}
            </button>
          </div>
        </form>

        <p v-if="error" class="aviso error" role="alert">{{ error }}</p>
        <p v-if="aviso" class="aviso ok" role="status">{{ aviso }}</p>
      </div>

      <p v-if="total === 0" class="nota">Aún no hay reseñas. ¡Sé el primero en opinar!</p>

      <ul v-else class="lista">
        <li v-for="(r, i) in visibles" :key="r.id" class="resena anim-subir" :style="{ '--i': i % 5 }">
          <div class="avatar" aria-hidden="true">{{ inicial(r.autor) }}</div>
          <div class="cuerpo">
            <div class="linea">
              <strong>{{ r.autor }}</strong>
              <span v-if="r.esMia" class="tuya">Tu reseña</span>
              <span class="verificada">Compra verificada</span>
            </div>
            <div class="linea">
              <Estrellas :valor="r.calificacion" compacto :total="undefined" />
              <span class="fecha">{{ formatearFecha(r.creado) }}</span>
            </div>
            <p v-if="r.comentario" class="texto">{{ r.comentario }}</p>
            <button v-if="r.esMia || esAdmin" type="button" class="borrar btn-texto peligro" @click="eliminar(r)">Eliminar</button>
          </div>
        </li>
      </ul>

      <button v-if="total > mostrar" type="button" class="btn-secundario" @click="mostrar += 5">
        Ver más reseñas
      </button>
    </template>
  </section>
</template>

<style scoped>
.resenas {
  margin-top: 56px;
  padding-top: 32px;
  border-top: 1px solid var(--line);
}
h2 {
  margin: 0 0 18px;
  font-family: var(--font-display);
  font-size: 24px;
}
h3 {
  margin: 0 0 10px;
  font-size: 16px;
}
.resumen {
  display: grid;
  grid-template-columns: 200px minmax(0, 1fr);
  gap: 32px;
  align-items: center;
  margin-bottom: 24px;
}
.promedio {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 6px;
}
.promedio strong {
  font-size: 48px;
  line-height: 1;
}
.barras {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.barras li {
  display: grid;
  grid-template-columns: 36px minmax(0, 1fr) 32px;
  gap: 10px;
  align-items: center;
  font-size: 12.5px;
  color: var(--muted);
}
.pista {
  height: 8px;
  background: var(--surface-2);
  border-radius: 999px;
  overflow: hidden;
}
.pista .llena {
  display: block;
  height: 100%;
  background: #fbbf24;
  animation: crecer 0.8s ease backwards;
  transform-origin: left;
}
@keyframes crecer {
  from { transform: scaleX(0); }
  to   { transform: scaleX(1); }
}

.formulario {
  margin-bottom: 28px;
}
.formulario p {
  margin: 0 0 10px;
}

.estrellas-input {
  display: flex;
  gap: 4px;
  margin-bottom: 14px;
}
.estrellas-input button {
  background: transparent;
  border: 0;
  padding: 0 2px;
  font-size: 32px;
  line-height: 1;
  color: var(--line);
  cursor: pointer;
  transition: transform 0.1s ease;
}
.estrellas-input button.llena {
  color: #fbbf24;
  animation: latido 0.3s ease;
}
.estrellas-input button:hover {
  transform: scale(1.12);
}

.campo {
  display: flex;
  flex-direction: column;
  gap: 6px;
  font-size: 13px;
  color: var(--muted);
}
.campo textarea {
  resize: vertical;
}
.contador {
  align-self: flex-end;
}
.acciones {
  margin-top: 12px;
}

.lista {
  list-style: none;
  margin: 0 0 16px;
  padding: 0;
  display: flex;
  flex-direction: column;
}
.resena {
  display: grid;
  grid-template-columns: 40px minmax(0, 1fr);
  gap: 14px;
  padding: 16px 0;
  border-bottom: 1px solid var(--line);
}
.avatar {
  display: grid;
  place-items: center;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background: var(--violet);
  color: #fff;
  font-weight: 700;
}
.linea {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 10px;
  margin-bottom: 4px;
}
.tuya {
  padding: 1px 8px;
  border-radius: 999px;
  background: rgba(34, 211, 238, 0.15);
  color: var(--cyan);
  font-size: 11px;
  font-weight: 700;
}
.verificada {
  font-size: 11.5px;
  color: var(--lime);
}
.fecha {
  font-size: 12px;
  color: var(--muted);
}
.texto {
  margin: 6px 0 0;
  color: #c3cce0;
  font-size: 14.5px;
  white-space: pre-line;
  overflow-wrap: anywhere;
}
.borrar {
  margin-top: 6px;
  font-size: 12.5px;
}

@media (max-width: 640px) {
  .resumen {
    grid-template-columns: 1fr;
    gap: 18px;
  }
}
</style>