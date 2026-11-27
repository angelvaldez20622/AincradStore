<script setup lang="ts">
import { computed } from 'vue'

const props = withDefaults(defineProps<{ valor?: number; total?: number; compacto?: boolean }>(), {
  valor: 0,
  total: undefined,
  compacto: false,
})

const v = computed(() => Number(props.valor) || 0)
const porcentaje = computed(() => Math.max(0, Math.min(100, (v.value / 5) * 100)))
const sinDatos = computed(() => props.total === 0)
</script>

<template>
  <span class="estrellas" :class="{ compacto }">
    <span v-if="sinDatos" class="sin">Sin calificaciones</span>
    <template v-else>
      <span class="barra" role="img" :aria-label="`${v.toFixed(1)} de 5 estrellas`">
        <span class="base" aria-hidden="true">★★★★★</span>
        <span class="relleno" aria-hidden="true" :style="{ width: porcentaje + '%' }">★★★★★</span>
      </span>
      <span class="num">{{ v.toFixed(1) }}</span>
      <span v-if="total !== undefined" class="total">({{ total }})</span>
    </template>
  </span>
</template>

<style scoped>
.estrellas {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
}
.estrellas.compacto {
  font-size: 12px;
  gap: 4px;
}
.barra {
  position: relative;
  display: inline-block;
  letter-spacing: 1px;
  line-height: 1;
}
.base {
  color: var(--line);
}
.relleno {
  position: absolute;
  top: 0;
  left: 0;
  overflow: hidden;
  white-space: nowrap;
  color: #fbbf24;
}
.num {
  font-weight: 700;
}
.total,
.sin {
  color: var(--muted);
}
</style>