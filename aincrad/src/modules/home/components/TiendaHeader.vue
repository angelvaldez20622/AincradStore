<script setup lang="ts">
import { ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import UserMenu from '@/modules/home/components/UserMenu.vue'
import { useCarritoStore } from '@/store/carrito'

const route = useRoute()
const router = useRouter()
const carrito = useCarritoStore()

const texto = ref(String(route.query.buscar ?? ''))
watch(
  () => route.query.buscar,
  (valor) => {
    texto.value = String(valor ?? '')
  },
)

function buscar() {
  const consulta = texto.value.trim()
  router.push({ name: 'home', query: consulta ? { buscar: consulta } : {} })
}
</script>

<template>
  <header class="topbar">
    <div class="topbar-inner">
      <RouterLink class="brand" :to="{ name: 'home' }">Aincrad-Store</RouterLink>

      <form class="search" role="search" @submit.prevent="buscar">
        <input v-model="texto" type="search" placeholder="Buscar productos" aria-label="Buscar productos" />
        <button type="submit" class="btn-search">Buscar</button>
      </form>

      <UserMenu />

      <button class="cart" type="button" @click="carrito.abrir()">Carrito {{ carrito.total }}</button>
    </div>
  </header>
</template>

<style scoped>
.topbar {
  position: sticky;
  top: 0;
  z-index: 10;
  background: rgba(10, 15, 28, 0.92);
  backdrop-filter: blur(8px);
  border-bottom: 2px solid var(--violet);
}
.topbar-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 12px 20px;
  display: flex;
  align-items: center;
  gap: 16px;
}
.brand {
  font-family: var(--font-display);
  font-weight: 700;
  font-size: 18px;
  color: var(--text);
  text-decoration: none;
  white-space: nowrap;
}

.search {
  flex: 1;
  display: flex;
  gap: 8px;
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 12px;
  padding: 4px;
}
.search input {
  flex: 1;
  min-width: 0;
  background: transparent;
  border: 0;
  color: var(--text);
  padding: 8px 12px;
  outline: none;
}
.search:focus-within {
  border-color: var(--violet);
}
.search input::placeholder {
  color: var(--muted);
}
.btn-search {
  border: 0;
  border-radius: 9px;
  padding: 8px 18px;
  font-weight: 700;
  background: var(--lime);
  color: var(--lime-ink);
}

.cart {
  background: var(--surface);
  color: var(--text);
  border: 1px solid var(--line);
  border-radius: 12px;
  padding: 10px 16px;
  font-weight: 600;
  white-space: nowrap;
}
.cart:hover {
  border-color: #33466f;
}

@media (max-width: 640px) {
  .topbar-inner {
    flex-wrap: wrap;
    gap: 10px;
  }
  .search {
    order: 3;
    flex-basis: 100%;
  }
  .cart {
    margin-left: auto;
  }
}
</style>