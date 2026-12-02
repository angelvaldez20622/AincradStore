<script setup lang="ts">
import { onMounted } from 'vue'
import TiendaHeader from '@/modules/home/components/TiendaHeader.vue'
import CarritoLateral from '@/modules/home/components/CarritoLateral.vue'
import AuthModal from '@/modules/auth/components/AuthModal.vue'
import { useAuthStore } from '@/store/auth'

const auth = useAuthStore()
onMounted(() => auth.cargarSesion()) // restaura la sesión si ya había una
</script>

<template>
  <TiendaHeader />
  <RouterView v-slot="{ Component }">
    <Transition name="pagina" mode="out-in">
      <component :is="Component" />
    </Transition>
  </RouterView>
  <CarritoLateral />
  <AuthModal />
</template>
