<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { storeToRefs } from 'pinia'
import { useSociosStore } from '@/store/socios'

const socios = useSociosStore()
const { Solicitudes: solicitudes } = storeToRefs(socios)

const filtro = ref<'pendiente' | ''>('pendiente')
const cargando = ref(true)
const error = ref('')
const procesando = ref<number | null>(null)

function fecha(valor: string) {
  return new Date(valor).toLocaleDateString('es-MX', { day: 'numeric', month: 'short', year: 'numeric' })
}

async function cargar() {
  cargando.value = true
  error.value = ''
  const resp = await socios.getSolicitudes(filtro.value)
  if (!resp.status) error.value = resp.message || 'No se pudieron cargar las solicitudes.'
  cargando.value = false
}

function cambiarFiltro(nuevo: 'pendiente' | '') {
  filtro.value = nuevo
  cargar()
}

async function resolver(id: number, aprobar: boolean) {
  procesando.value = id
  error.value = ''
  const resp = await socios.resolverSolicitud(id, aprobar)
  procesando.value = null
  if (!resp.status) {
    error.value = resp.message || 'No se pudo resolver la solicitud.'
    return
  }
  cargar()
}

onMounted(cargar)
</script>

<template>
  <main class="page">
    <h1>Solicitudes de socio</h1>

    <nav class="tabs" aria-label="Filtro">
      <button type="button" class="tab" :class="{ active: filtro === 'pendiente' }" @click="cambiarFiltro('pendiente')">
        Pendientes
      </button>
      <button type="button" class="tab" :class="{ active: filtro === '' }" @click="cambiarFiltro('')">
        Todas
      </button>
    </nav>

    <p v-if="error" class="aviso error" role="alert">{{ error }}</p>
    <p v-else-if="cargando" class="aviso">Cargando…</p>
    <p v-else-if="solicitudes.length === 0" class="aviso">
      {{ filtro === 'pendiente' ? 'No hay solicitudes pendientes.' : 'Aún no hay solicitudes.' }}
    </p>

    <ul v-else class="lista">
      <li v-for="s in solicitudes" :key="s.id" class="item">
        <div class="cabecera">
          <div>
            <strong>{{ s.nombre }}</strong>
            <span class="correo">{{ s.correo }}</span>
          </div>
          <span class="estado" :class="s.estado">{{ s.estado }}</span>
        </div>
        <p class="motivo">{{ s.motivo }}</p>
        <p class="fecha">Enviada el {{ fecha(s.fechaSolicitud) }}</p>

        <div v-if="s.estado === 'pendiente'" class="acciones">
          <button type="button" class="aprobar" :disabled="procesando === s.id" @click="resolver(s.id, true)">
            Aprobar
          </button>
          <button type="button" class="rechazar" :disabled="procesando === s.id" @click="resolver(s.id, false)">
            Rechazar
          </button>
        </div>
      </li>
    </ul>
  </main>
</template>

<style scoped>
.page {
  max-width: 800px;
  margin: 0 auto;
  padding: 28px 20px 64px;
}
h1 {
  margin: 0 0 20px;
  font-family: var(--font-display);
  font-size: clamp(26px, 3.5vw, 34px);
}
.tabs {
  display: flex;
  gap: 8px;
  margin-bottom: 20px;
}
.tab {
  background: transparent;
  color: var(--muted);
  border: 0;
  border-radius: 999px;
  padding: 7px 16px;
  font-size: 13.5px;
  font-weight: 600;
}
.tab:hover {
  color: var(--text);
}
.tab.active {
  background: var(--lime);
  color: var(--lime-ink);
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
.lista {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 14px;
}
.item {
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 14px;
  padding: 18px;
}
.cabecera {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 12px;
}
.correo {
  display: block;
  font-size: 12px;
  color: var(--muted);
}
.estado {
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  padding: 4px 10px;
  border-radius: 999px;
  border: 1px solid transparent;
}
.estado.pendiente {
  color: #fbbf24;
  background: rgba(245, 158, 11, 0.14);
  border-color: rgba(245, 158, 11, 0.35);
}
.estado.aprobada {
  color: #5eead4;
  background: rgba(20, 184, 166, 0.14);
  border-color: rgba(20, 184, 166, 0.35);
}
.estado.rechazada {
  color: #fca5a5;
  background: rgba(239, 68, 68, 0.12);
  border-color: rgba(239, 68, 68, 0.3);
}
.motivo {
  margin: 12px 0 6px;
  font-size: 14.5px;
  color: #c3cce0;
  overflow-wrap: anywhere;
}
.fecha {
  margin: 0;
  font-size: 12px;
  color: var(--muted);
}
.acciones {
  display: flex;
  gap: 10px;
  margin-top: 14px;
}
.acciones button {
  border-radius: 10px;
  padding: 9px 18px;
  font-weight: 700;
  font-size: 13.5px;
}
.aprobar {
  border: 0;
  background: var(--lime);
  color: var(--lime-ink);
}
.rechazar {
  background: transparent;
  color: #fca5a5;
  border: 1px solid rgba(239, 68, 68, 0.4);
}
.acciones button:disabled {
  opacity: 0.5;
  cursor: wait;
}
.tab:focus-visible,
.acciones button:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}
</style>