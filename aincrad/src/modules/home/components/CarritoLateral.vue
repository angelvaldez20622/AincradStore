<script setup lang="ts">
import { computed, onMounted, onUnmounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useCarritoStore } from '@/store/carrito'
import { mxn, enOferta, precioFinal } from '@/utils/utils'
import AvisosCarrito from '@/modules/home/components/AvisosCarrito.vue'

const carrito = useCarritoStore()
const router = useRouter()

const progreso = computed(() => Math.min(100, (carrito.subtotal / carrito.envioGratisDesde) * 100))

// Cada vez que se abre el carrito se revisan ofertas, precios y existencias
watch(
  () => carrito.abierto,
  (abierto) => {
    if (abierto) carrito.revalidar()
  },
)

function irACheckout() {
  carrito.cerrar()
  router.push('/checkout')
}

function alTeclear(e: KeyboardEvent) {
  if (e.key === 'Escape' && carrito.abierto) carrito.cerrar()
}
onMounted(() => window.addEventListener('keydown', alTeclear))
onUnmounted(() => window.removeEventListener('keydown', alTeclear))
</script>

<template>
  <div v-if="carrito.abierto" class="fondo" @click="carrito.cerrar()"></div>

  <aside class="panel" :class="{ abierto: carrito.abierto }" role="dialog" aria-label="Carrito de compras" :aria-hidden="!carrito.abierto">
    <header class="cabecera">
      <h2>Tu carrito <span v-if="carrito.total">({{ carrito.total }})</span></h2>
      <button type="button" class="cerrar" aria-label="Cerrar carrito" @click="carrito.cerrar()">✕</button>
    </header>

    <AvisosCarrito />

    <div v-if="carrito.items.length === 0" class="vacio">
      <p>Tu carrito está vacío.</p>
      <p class="chico">Agrega un producto para empezar.</p>
    </div>

    <template v-else>
      <div class="envio">
        <p v-if="carrito.faltaParaEnvioGratis > 0">
          Te faltan <strong>{{ mxn.format(carrito.faltaParaEnvioGratis) }}</strong> para envío gratis.
        </p>
        <p v-else><strong>¡Tienes envío gratis!</strong></p>
        <div class="barra"><span :style="{ width: progreso + '%' }"></span></div>
      </div>

      <ul class="lista">
        <li v-for="item in carrito.items" :key="item.producto.id" class="item">
          <div class="info">
            <strong>{{ item.producto.nombre }}</strong>
            <span class="chico">{{ item.producto.condicion }}</span>
            <span class="precio">
              {{ mxn.format(precioFinal(item.producto)) }}
              <s v-if="enOferta(item.producto)" class="viejo">{{ mxn.format(item.producto.precio) }}</s>
            </span>
          </div>
          <div class="cantidad">
            <button type="button" aria-label="Quitar uno" @click="carrito.cambiarCantidad(item.producto.id, -1)">−</button>
            <span>{{ item.cantidad }}</span>
            <button
              type="button"
              aria-label="Agregar uno"
              :disabled="item.cantidad >= item.producto.stock"
              @click="carrito.cambiarCantidad(item.producto.id, 1)"
            >
              +
            </button>
          </div>
          <button type="button" class="quitar" @click="carrito.quitar(item.producto.id)">Quitar</button>
        </li>
      </ul>

      <footer class="pie">
        <div class="subtotal">
          <span>Subtotal (IVA incluido)</span>
          <strong>{{ mxn.format(carrito.subtotal) }}</strong>
        </div>
        <button type="button" class="pagar" @click="irACheckout">Continuar con la compra</button>
        <button type="button" class="vaciar" @click="carrito.vaciar()">Vaciar carrito</button>
      </footer>
    </template>
  </aside>
</template>

<style scoped>
.fondo {
  position: fixed;
  inset: 0;
  background: rgba(3, 6, 14, 0.6);
  z-index: 20;
}
.panel {
  position: fixed;
  top: 0;
  right: 0;
  bottom: 0;
  width: min(400px, 100%);
  display: flex;
  flex-direction: column;
  background: var(--surface);
  border-left: 1px solid var(--line);
  z-index: 30;
  transform: translateX(100%);
  visibility: hidden;
  transition: transform 0.25s ease, visibility 0.25s;
}
.panel.abierto {
  transform: translateX(0);
  visibility: visible;
}

.cabecera {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 20px;
  border-bottom: 1px solid var(--line);
}
.cabecera h2 {
  margin: 0;
  font-family: var(--font-display);
  font-size: 20px;
}
.cerrar {
  background: transparent;
  border: 0;
  color: var(--muted);
  font-size: 18px;
  padding: 4px 8px;
  border-radius: 8px;
}
.cerrar:hover {
  color: var(--text);
}

.vacio {
  padding: 40px 20px;
  text-align: center;
  color: var(--muted);
}
.chico {
  font-size: 12px;
  color: var(--muted);
}

.envio {
  padding: 14px 20px 6px;
  font-size: 13px;
}
.envio p {
  margin: 0 0 8px;
}
.envio strong {
  color: var(--lime);
}
.barra {
  height: 6px;
  background: var(--surface-2);
  border-radius: 999px;
  overflow: hidden;
}
.barra span {
  display: block;
  height: 100%;
  background: var(--lime);
  transition: width 0.3s ease;
}

.lista {
  list-style: none;
  margin: 0;
  padding: 8px 20px;
  overflow-y: auto;
  flex: 1;
}
.item {
  display: grid;
  grid-template-columns: 1fr auto;
  gap: 6px 12px;
  padding: 14px 0;
  border-bottom: 1px solid var(--line);
}
.info {
  display: flex;
  flex-direction: column;
  gap: 2px;
  font-size: 14px;
}
.precio {
  font-weight: 700;
}
.viejo {
  margin-left: 6px;
  font-weight: 400;
  font-size: 12px;
  color: var(--muted);
}
.cantidad {
  display: flex;
  align-items: center;
  gap: 8px;
}
.cantidad button {
  width: 28px;
  height: 28px;
  border-radius: 8px;
  border: 1px solid var(--line);
  background: var(--surface-2);
  color: var(--text);
}
.cantidad button:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
.quitar {
  grid-column: 1 / -1;
  justify-self: start;
  background: transparent;
  border: 0;
  padding: 0;
  font-size: 12px;
  color: #fca5a5;
}

.pie {
  padding: 16px 20px 20px;
  border-top: 1px solid var(--line);
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.subtotal {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  font-size: 14px;
}
.subtotal strong {
  font-size: 22px;
}
.pagar {
  border: 0;
  border-radius: 10px;
  padding: 12px;
  font-weight: 700;
  background: var(--lime);
  color: var(--lime-ink);
}
.vaciar {
  background: transparent;
  border: 0;
  color: var(--muted);
  font-size: 13px;
}
.vaciar:hover {
  color: var(--text);
}
button:focus-visible {
  outline: 2px solid var(--cyan);
  outline-offset: 2px;
}
</style>