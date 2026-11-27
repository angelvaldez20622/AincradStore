<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { storeToRefs } from 'pinia'
import { useAuthStore } from '@/store/auth'
import { useSociosStore } from '@/store/socios'

const auth = useAuthStore()
const socios = useSociosStore()
const { MiSolicitud: solicitud } = storeToRefs(socios)

const motivo = ref('')
const error = ref('')
const enviando = ref(false)
const cargando = ref(true)

const esSocio = computed(() => auth.usuario?.rol === 'socio' || auth.usuario?.rol === 'admin')
const pendiente = computed(() => solicitud.value?.estado === 'pendiente')
const rechazada = computed(() => solicitud.value?.estado === 'rechazada')

function fecha(valor: string) {
  return new Date(valor).toLocaleDateString('es-MX', { day: 'numeric', month: 'long', year: 'numeric' })
}

async function enviar() {
  error.value = ''
  if (motivo.value.trim().length < 10) {
    error.value = 'Cuéntanos un poco más (mínimo 10 caracteres).'
    return
  }
  enviando.value = true
  const resp = await socios.enviarSolicitud(motivo.value.trim())
  enviando.value = false

  if (!resp.status) {
    error.value = resp.message || 'No se pudo enviar la solicitud.'
    return
  }
  motivo.value = ''
}

onMounted(async () => {
  await auth.cargarSesion() // refresca el rol por si la solicitud ya fue aprobada
  await socios.getMiSolicitud()
  cargando.value = false
})
</script>

<template>
  <main class="page">
    <h1>Ser socio</h1>

    <p v-if="cargando" class="aviso">Cargando…</p>

    <section v-else-if="esSocio" class="tarjeta">
      <p><strong>¡Ya eres {{ auth.rolEtiqueta.toLowerCase() }}!</strong></p>
      <p class="texto">Tu cuenta ya tiene permisos para publicar artículos en la tienda.</p>
    </section>

    <section v-else-if="pendiente" class="tarjeta">
      <p><strong>Tu solicitud está en revisión</strong></p>
      <p class="texto">
        La enviaste el {{ fecha(solicitud!.fechaSolicitud) }}. Cuando un administrador la revise,
        verás aquí el resultado.
      </p>
    </section>

    <section v-else class="tarjeta">
      <p class="texto">
        Como socio puedes publicar tus propios artículos en la tienda. Cuéntanos qué te gustaría
        vender y un administrador revisará tu solicitud.
      </p>

      <p v-if="rechazada" class="aviso error">
        Tu solicitud anterior no fue aprobada. Puedes enviar una nueva.
      </p>

      <form @submit.prevent="enviar" novalidate>
        <label>
          ¿Qué te gustaría vender?
          <textarea v-model="motivo" rows="5" maxlength="500"></textarea>
        </label>
        <p v-if="error" class="aviso error" role="alert">{{ error }}</p>
        <button type="submit" class="btn" :disabled="enviando">
          {{ enviando ? 'Enviando…' : 'Enviar solicitud' }}
        </button>
      </form>
    </section>
  </main>
</template>

<style scoped>
.page {
  max-width: 640px;
  margin: 0 auto;
  padding: 28px 20px 64px;
}
h1 {
  margin: 0 0 20px;
  font-family: var(--font-display);
  font-size: clamp(26px, 3.5vw, 34px);
}
.tarjeta {
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 16px;
  padding: 24px;
}
.tarjeta p {
  margin: 0 0 8px;
}
.texto {
  color: var(--muted);
  font-size: 14.5px;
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
  gap: 14px;
  margin-top: 16px;
}
label {
  display: flex;
  flex-direction: column;
  gap: 6px;
  font-size: 13px;
  color: var(--muted);
}
textarea {
  background: var(--bg);
  border: 1px solid var(--line);
  border-radius: 10px;
  padding: 10px 12px;
  color: var(--text);
  font: inherit;
  resize: vertical;
  outline: none;
}
textarea:focus {
  border-color: var(--violet);
}
.btn {
  border: 0;
  border-radius: 10px;
  padding: 12px;
  font-weight: 700;
  background: var(--lime);
  color: var(--lime-ink);
}
.btn:disabled {
  background: #2a3652;
  color: #7f8bab;
  cursor: wait;
}
.btn:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}
</style>