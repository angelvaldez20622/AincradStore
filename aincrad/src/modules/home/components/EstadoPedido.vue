<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{ estado: string }>()

const tipo = computed(() => {
  switch (props.estado) {
    case 'Pagado':
    case 'Entregado':
      return 'ok'
    case 'En preparación':
    case 'Enviado':
      return 'proceso'
    case 'Cancelado':
      return 'malo'
    default:
      return 'espera' // Pendiente de pago
  }
})
</script>

<template>
  <span class="estado" :class="tipo">{{ estado }}</span>
</template>

<style scoped>
.estado {
  display: inline-block;
  padding: 2px 10px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 700;
  white-space: nowrap;
  animation: aparecer 0.4s ease;
}
.ok { background: rgba(190, 242, 100, 0.15); color: var(--lime); }
.proceso { background: rgba(34, 211, 238, 0.15); color: var(--cyan); }
.espera { background: rgba(245, 158, 11, 0.15); color: #fbbf24; }
.malo { background: rgba(248, 113, 113, 0.15); color: #fca5a5; }
</style>