<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useAuthStore } from '@/store/auth'

const auth = useAuthStore()

const modo = computed(() => auth.modoModal)
const nombre = ref('')
const correo = ref('')
const password = ref('')
const error = ref('')
const enviando = ref(false)

function cambiarModo(nuevo: 'login' | 'registro') {
  auth.modoModal = nuevo
  error.value = ''
}

async function enviar() {
  error.value = ''
  if (modo.value === 'registro' && nombre.value.trim().length < 2) {
    error.value = 'Escribe tu nombre.'
    return
  }
  if (!correo.value.includes('@')) {
    error.value = 'Escribe un correo válido.'
    return
  }
  if (modo.value === 'registro' && password.value.length < 8) {
    error.value = 'La contraseña debe tener al menos 8 caracteres.'
    return
  }
  if (!password.value) {
    error.value = 'Escribe tu contraseña.'
    return
  }

  enviando.value = true
  const resp =
    modo.value === 'login'
      ? await auth.login(correo.value, password.value)
      : await auth.registrar(nombre.value, correo.value, password.value)
  enviando.value = false

  if (!resp.status) {
    error.value = resp.message || 'No se pudo completar la operación.'
    return
  }
  password.value = ''
}

watch(
  () => auth.modalAbierto,
  (abierto) => {
    if (!abierto) {
      error.value = ''
      password.value = ''
    }
  },
)

function alTeclear(e: KeyboardEvent) {
  if (e.key === 'Escape' && auth.modalAbierto) auth.cerrarModal()
}
onMounted(() => window.addEventListener('keydown', alTeclear))
onUnmounted(() => window.removeEventListener('keydown', alTeclear))
</script>

<template>
  <div v-if="auth.modalAbierto" class="modal-fondo" @click.self="auth.cerrarModal()">
    <div class="modal modal-caja" role="dialog" aria-modal="true" aria-label="Acceso a tu cuenta">
      <button type="button" class="cerrar btn-cerrar" aria-label="Cerrar" @click="auth.cerrarModal()">✕</button>

      <div class="tabs">
        <button type="button" class="tab" :class="{ active: modo === 'login' }" @click="cambiarModo('login')">Iniciar sesión</button>
        <button type="button" class="tab" :class="{ active: modo === 'registro' }" @click="cambiarModo('registro')">Crear cuenta</button>
      </div>

      <form class="form-col" novalidate @submit.prevent="enviar">
        <label v-if="modo === 'registro'">
          Nombre
          <input v-model="nombre" type="text" autocomplete="name" />
        </label>

        <label>
          Correo
          <input v-model="correo" type="email" autocomplete="email" />
        </label>

        <label>
          Contraseña
          <input
            v-model="password"
            type="password"
            :autocomplete="modo === 'login' ? 'current-password' : 'new-password'"
          />
        </label>

        <p v-if="error" class="aviso error" role="alert">{{ error }}</p>

        <button type="submit" class="btn-lima btn-bloque btn-grande" :disabled="enviando">
          {{ enviando ? 'Un momento…' : modo === 'login' ? 'Entrar' : 'Crear cuenta' }}
        </button>
      </form>
    </div>
  </div>
</template>

<style scoped>
.modal {
  width: min(400px, 100%);
}
.cerrar {
  position: absolute;
  top: 12px;
  right: 12px;
}
.tabs {
  margin-bottom: 20px;
}
.aviso.error {
  margin: 0;
  font-size: 13px;
}
</style>
