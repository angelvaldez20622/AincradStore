<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useAuthStore } from '@/store/auth'

const auth = useAuthStore()
const route = useRoute()

const abierto = ref(false)
const contenedor = ref<HTMLElement | null>(null)

const inicial = computed(() => auth.nombreMostrado.charAt(0).toUpperCase())

function alternar() {
  abierto.value = !abierto.value
}
function cerrar() {
  abierto.value = false
}
function abrirAcceso(modo: 'login' | 'registro') {
  cerrar()
  auth.abrirModal(modo)
}
function salir() {
  cerrar()
  auth.cerrarSesion()
}

function alHacerClic(e: MouseEvent) {
  if (contenedor.value && !contenedor.value.contains(e.target as Node)) cerrar()
}
function alTeclear(e: KeyboardEvent) {
  if (e.key === 'Escape') cerrar()
}

onMounted(() => {
  document.addEventListener('click', alHacerClic)
  document.addEventListener('keydown', alTeclear)
})
onUnmounted(() => {
  document.removeEventListener('click', alHacerClic)
  document.removeEventListener('keydown', alTeclear)
})

watch(() => route.fullPath, cerrar)
</script>

<template>
  <div ref="contenedor" class="menu-usuario">
    <button type="button" class="disparador" aria-haspopup="menu" :aria-expanded="abierto" @click="alternar">
      <span class="avatar" :class="{ guest: !auth.autenticado }">{{ inicial }}</span>
      <span class="nombre">{{ auth.nombreMostrado }}</span>
      <span class="caret" aria-hidden="true">▾</span>
    </button>

    <div v-if="abierto" class="panel anim-emerger" role="menu">
      <template v-if="auth.autenticado">
        <div class="cabecera">
          <strong>{{ auth.usuario?.nombre }}</strong>
          <span>{{ auth.usuario?.correo }}</span>
          <em class="rol">{{ auth.rolEtiqueta }}</em>
        </div>
        <RouterLink class="item" role="menuitem" :to="{ name: 'configuracion' }">Configuración</RouterLink>
        <RouterLink
          v-if="auth.usuario?.rol === 'cliente'"
          class="item"
          role="menuitem"
          :to="{ name: 'ser-socio' }"
        >
          Ser socio
        </RouterLink>
        <RouterLink
          v-if="auth.usuario?.rol === 'admin'"
          class="item"
          role="menuitem"
          :to="{ name: 'admin-solicitudes' }"
        >
          Solicitudes de socio
        </RouterLink>
        <RouterLink
          v-if="auth.usuario?.rol === 'socio' || auth.usuario?.rol === 'admin'"
          class="item"
          role="menuitem"
          :to="{ name: 'mis-articulos' }"
        >
          {{ auth.usuario?.rol === 'admin' ? 'Artículos' : 'Mis artículos' }}
        </RouterLink>
        <RouterLink
          v-if="auth.usuario?.rol === 'admin'"
          class="item"
          role="menuitem"
          :to="{ name: 'admin-ofertas' }"
        >
          Ofertas del día
        </RouterLink>
        <button type="button" class="item salir" role="menuitem" @click="salir">Cerrar sesión</button>
      </template>

      <template v-else>
        <p class="aviso">Estás como visitante</p>
        <button type="button" class="item" role="menuitem" @click="abrirAcceso('login')">Iniciar sesión</button>
        <button type="button" class="item" role="menuitem" @click="abrirAcceso('registro')">Crear cuenta</button>
      </template>
    </div>
  </div>
</template>

<style scoped>
.menu-usuario {
  position: relative;
}
.disparador {
  display: flex;
  align-items: center;
  gap: 8px;
  background: transparent;
  border: 1px solid transparent;
  border-radius: 12px;
  padding: 6px 10px;
  color: var(--text);
  font-size: 13px;
  font-weight: 600;
}
.disparador:hover,
.disparador[aria-expanded='true'] {
  background: var(--surface);
  border-color: var(--line);
}
.avatar {
  display: grid;
  place-items: center;
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: var(--lime);
  color: var(--lime-ink);
  font-size: 13px;
  font-weight: 700;
}
.avatar.guest {
  background: var(--surface-2);
  color: var(--muted);
}
.nombre {
  max-width: 140px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.caret {
  color: var(--muted);
  font-size: 11px;
}

.panel {
  position: absolute;
  top: calc(100% + 8px);
  right: 0;
  z-index: 20;
  width: 240px;
  padding: 6px;
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 14px;
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.45);
  transform-origin: top right;
}
.cabecera {
  display: flex;
  flex-direction: column;
  gap: 2px;
  padding: 10px 12px 12px;
  margin-bottom: 4px;
  border-bottom: 1px solid var(--line);
  font-size: 13px;
}
.cabecera span {
  color: var(--muted);
  font-size: 12px;
  overflow: hidden;
  text-overflow: ellipsis;
}
.rol {
  align-self: flex-start;
  margin-top: 6px;
  font-style: normal;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  color: var(--cyan);
}
.aviso {
  margin: 0;
  padding: 8px 12px 6px;
  font-size: 12px;
  color: var(--muted);
}
.item {
  display: block;
  width: 100%;
  text-align: left;
  background: transparent;
  border: 0;
  border-radius: 8px;
  padding: 9px 12px;
  color: var(--text);
  font-size: 14px;
  text-decoration: none;
}
.item {
  transition: background 0.15s ease, padding-left 0.15s ease;
}
.item:hover {
  background: var(--surface-2);
  padding-left: 16px;
}
.salir {
  color: #fca5a5;
}
</style>