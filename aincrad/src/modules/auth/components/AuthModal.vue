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
  <div v-if="auth.modalAbierto" class="fondo" @click.self="auth.cerrarModal()">
    <div class="modal" role="dialog" aria-modal="true" aria-label="Acceso a tu cuenta">
      <button type="button" class="cerrar" aria-label="Cerrar" @click="auth.cerrarModal()">✕</button>

      <div class="tabs">
        <button type="button" :class="{ activa: modo === 'login' }" @click="cambiarModo('login')">Iniciar sesión</button>
        <button type="button" :class="{ activa: modo === 'registro' }" @click="cambiarModo('registro')">Crear cuenta</button>
      </div>

      <form @submit.prevent="enviar" novalidate>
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

        <p v-if="error" class="error" role="alert">{{ error }}</p>

        <button type="submit" class="enviar" :disabled="enviando">
          {{ enviando ? 'Un momento…' : modo === 'login' ? 'Entrar' : 'Crear cuenta' }}
        </button>
      </form>
    </div>
  </div>
</template>

<style scoped>
.fondo {
  position: fixed;
  inset: 0;
  z-index: 40;
  display: grid;
  place-items: center;
  padding: 16px;
  background: rgba(3, 6, 14, 0.7);
}
.modal {
  position: relative;
  width: min(400px, 100%);
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 16px;
  padding: 24px;
}
.cerrar {
  position: absolute;
  top: 12px;
  right: 12px;
  background: transparent;
  border: 0;
  color: var(--muted);
  font-size: 18px;
  padding: 4px 8px;
}
.cerrar:hover {
  color: var(--text);
}
.tabs {
  display: flex;
  gap: 8px;
  margin-bottom: 20px;
}
.tabs button {
  background: transparent;
  border: 0;
  border-radius: 999px;
  padding: 7px 14px;
  color: var(--muted);
  font-weight: 600;
  font-size: 14px;
}
.tabs button.activa {
  background: var(--lime);
  color: var(--lime-ink);
}
form {
  display: flex;
  flex-direction: column;
  gap: 14px;
}
label {
  display: flex;
  flex-direction: column;
  gap: 6px;
  font-size: 13px;
  color: var(--muted);
}
input {
  background: var(--bg);
  border: 1px solid var(--line);
  border-radius: 10px;
  padding: 10px 12px;
  color: var(--text);
  outline: none;
}
input:focus {
  border-color: var(--violet);
}
.error {
  margin: 0;
  font-size: 13px;
  color: #fca5a5;
  background: rgba(239, 68, 68, 0.1);
  border: 1px solid rgba(239, 68, 68, 0.3);
  border-radius: 10px;
  padding: 10px 12px;
}
.enviar {
  border: 0;
  border-radius: 10px;
  padding: 12px;
  font-weight: 700;
  background: var(--lime);
  color: var(--lime-ink);
}
.enviar:disabled {
  background: #2a3652;
  color: #7f8bab;
  cursor: wait;
}
button:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}
</style>