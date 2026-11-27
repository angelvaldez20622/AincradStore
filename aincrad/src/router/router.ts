import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'

import Home from '@/modules/home/views/HomeView.vue'
import ProductoDetalle from '@/modules/home/views/ProductoDetalleView.vue'
import Configuracion from '@/modules/home/views/ConfiguracionView.vue'
import SerSocio from '@/modules/home/views/SerSocioView.vue'
import AdminSolicitudes from '@/modules/home/views/AdminSolicitudesView.vue'
import Articulos from '@/modules/home/views/ArticulosView.vue'
import ArticuloForm from '@/modules/home/views/ArticuloFormView.vue'
import { useAuthStore } from '@/store/auth'
import CheckoutView from '@/modules/home/views/CheckoutView.vue'
import PedidoView from '@/modules/home/views/PedidoView.vue'
import OfertasAdmin from '@/modules/home/views/OfertasAdminView.vue'

const createRoute = (
  path: string,
  component: any,
  name?: string,
  requiereSesion = false,
  roles: string[] = [],
): RouteRecordRaw => ({
  path,
  name,
  component,
  beforeEnter: async () => {
    // Equivalente a pageBeforeIn de tu intranet: aquí irían renew(), SET_OPTION(), etc.
    if (!requiereSesion) return

    const auth = useAuthStore()
    if (!auth.token) {
      auth.abrirModal('login')
      return { name: 'home' }
    }

    if (roles.length > 0) {
      if (!auth.usuario) await auth.cargarSesion() // al recargar directo en esta ruta
      if (!auth.usuario || !roles.includes(auth.usuario.rol)) return { name: 'home' }
    }
  },
})

const rutas: RouteRecordRaw[] = [
  createRoute('/', Home, 'home'),
  createRoute('/producto/:id', ProductoDetalle, 'producto'),
  createRoute('/configuracion', Configuracion, 'configuracion', true),
  createRoute('/ser-socio', SerSocio, 'ser-socio', true),
  createRoute('/admin/solicitudes', AdminSolicitudes, 'admin-solicitudes', true, ['admin']),
  createRoute('/mis-articulos', Articulos, 'mis-articulos', true, ['socio', 'admin']),
  createRoute('/mis-articulos/nuevo', ArticuloForm, 'articulo-nuevo', true, ['socio', 'admin']),
  createRoute('/mis-articulos/:id/editar', ArticuloForm, 'articulo-editar', true, ['socio', 'admin']),
  createRoute('/checkout', CheckoutView, 'checkout'),
  createRoute('/pedido/:numero', PedidoView, 'pedido'),
  createRoute('/admin/ofertas', OfertasAdmin, 'admin-ofertas', true, ['admin']),
]

const router = createRouter({
  history: createWebHistory(),
  routes: rutas,
  scrollBehavior: () => ({ top: 0 }), // cada página abre desde arriba
})

export default router