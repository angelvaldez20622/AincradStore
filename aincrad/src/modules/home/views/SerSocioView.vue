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
  <main class="pagina ancho-640">
    <h1 class="titulo-pagina">Ser socio</h1>

    <p v-if="cargando" class="aviso">Cargando…</p>

    <section v-else-if="esSocio" class="caja-lg anim-fade">
      <p><strong>¡Ya eres {{ auth.rolEtiqueta.toLowerCase() }}!</strong></p>
      <p class="texto">Tu cuenta ya tiene permisos para publicar artículos en la tienda.</p>
    </section>

    <section v-else-if="pendiente" class="caja-lg anim-fade">
      <p><strong>Tu solicitud está en revisión</strong></p>
      <p class="texto">
        La enviaste el {{ fecha(solicitud!.fechaSolicitud) }}. Cuando un administrador la revise,
        verás aquí el resultado.
      </p>
    </section>

    <section v-else class="caja-lg anim-fade">
      <p class="texto">
        Como socio puedes publicar tus propios artículos en la tienda. Cuéntanos qué te gustaría
        vender y un administrador revisará tu solicitud.
      </p>

      <p v-if="rechazada" class="aviso error">
        Tu solicitud anterior no fue aprobada. Puedes enviar una nueva.
      </p>

      <form class="form-col" novalidate @submit.prevent="enviar">
        <label>
          ¿Qué te gustaría vender?
          <textarea v-model="motivo" rows="5" maxlength="500"></textarea>
        </label>
        <p v-if="error" class="aviso error" role="alert">{{ error }}</p>
        <button type="submit" class="btn-lima btn-bloque btn-grande" :disabled="enviando">
          {{ enviando ? 'Enviando…' : 'Enviar solicitud' }}
        </button>
      </form>
    </section>
  </main>
</template>

<style scoped>
.caja-lg p {
  margin: 0 0 8px;
}
.texto {
  color: var(--muted);
  font-size: 14.5px;
}
form {
  margin-top: 16px;
}
</style>
