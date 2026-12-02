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
  <main class="pagina ancho-800">
    <h1 class="titulo-pagina">Solicitudes de socio</h1>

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

    <ul v-else class="lista-limpia">
      <li v-for="(s, i) in solicitudes" :key="s.id" class="item caja tarjeta-viva anim-subir" :style="{ '--i': i }">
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
          <button type="button" class="btn-lima" :disabled="procesando === s.id" @click="resolver(s.id, true)">
            Aprobar
          </button>
          <button type="button" class="btn-peligro" :disabled="procesando === s.id" @click="resolver(s.id, false)">
            Rechazar
          </button>
        </div>
      </li>
    </ul>
  </main>
</template>

<style scoped>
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
</style>
