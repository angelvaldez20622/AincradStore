<script setup lang="ts">
import { useCarritoStore } from '@/store/carrito'

const carrito = useCarritoStore()
</script>

<template>
  <div v-if="carrito.avisos.length" class="avisos" role="alert">
    <ul>
      <li v-for="(aviso, i) in carrito.avisos" :key="i">{{ aviso }}</li>
    </ul>
    <button type="button" @click="carrito.descartarAvisos()">Entendido</button>
  </div>
</template>

<style scoped>
.avisos {
  margin: 12px 20px 0;
  padding: 12px 14px;
  border: 1px solid #f59e0b;
  background: rgba(245, 158, 11, 0.12);
  border-radius: 10px;
  font-size: 13px;
}
.avisos ul {
  margin: 0 0 8px;
  padding-left: 18px;
}
.avisos button {
  background: transparent;
  border: 0;
  padding: 0;
  color: #fbbf24;
  font-weight: 700;
  font-size: 12px;
}
</style>