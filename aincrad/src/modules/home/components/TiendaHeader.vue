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
        <button type="submit" class="btn-lima">Buscar</button>
      </form>

      <UserMenu />

      <button class="cart btn-secundario" type="button" @click="carrito.abrir()">
        Carrito <span :key="carrito.total" class="cuenta anim-rebote">{{ carrito.total }}</span>
      </button>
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
  transition: color 0.2s ease;
}
.brand:hover {
  color: var(--lime);
}

.search {
  flex: 1;
  display: flex;
  gap: 8px;
  background: var(--surface);
  border: 1px solid var(--line);
  border-radius: 12px;
  padding: 4px;
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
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
  box-shadow: 0 0 0 3px rgba(124, 58, 237, 0.2);
}
.search input::placeholder {
  color: var(--muted);
}

.cart {
  border-radius: 12px;
  padding: 10px 16px;
  font-size: 14px;
  font-weight: 600;
}
.cuenta {
  display: inline-block;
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
