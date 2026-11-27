import { defineStore } from 'pinia'
import { APIManager } from '@/utils/api'
import { dinero, precioFinal } from '@/utils/utils'
import type { Producto } from '@/store/productos'

const api = new APIManager()

export interface ItemCarrito {
  producto: Producto
  cantidad: number
}

const CLAVE_STORAGE = 'aincrad-carrito'
const ENVIO_GRATIS_DESDE = 1000 // debe coincidir con c_gratis_desde en sp_pedido_calcular

function leerGuardado(): ItemCarrito[] {
  try {
    const crudo = localStorage.getItem(CLAVE_STORAGE)
    return crudo ? (JSON.parse(crudo) as ItemCarrito[]) : []
  } catch {
    return []
  }
}

function guardar(items: ItemCarrito[]) {
  try {
    localStorage.setItem(CLAVE_STORAGE, JSON.stringify(items))
  } catch {
    // sin almacenamiento: el carrito vive solo mientras la página esté abierta
  }
}

export const useCarritoStore = defineStore('Carrito', {
  state: () => ({
    items: leerGuardado() as ItemCarrito[],
    abierto: false,
    envioGratisDesde: ENVIO_GRATIS_DESDE,
    avisos: [] as string[],
    revisando: false,
  }),

  getters: {
    total: (state): number => state.items.reduce((suma, i) => suma + i.cantidad, 0),

    subtotal: (state): number =>
      state.items.reduce((suma, i) => suma + precioFinal(i.producto) * i.cantidad, 0),

    faltaParaEnvioGratis(): number {
      return Math.max(0, this.envioGratisDesde - this.subtotal)
    },
  },

  actions: {
    agregar(producto: Producto, cantidad = 1) {
      const existente = this.items.find((i) => i.producto.id === producto.id)
      if (existente) {
        existente.cantidad = Math.min(existente.cantidad + cantidad, producto.stock)
      } else {
        this.items.push({ producto: { ...producto }, cantidad: Math.min(cantidad, producto.stock) })
      }
      this.abierto = true // confirma sin sacar al cliente de la página
      guardar(this.items)
    },

    cambiarCantidad(idProducto: number, delta: number) {
      const item = this.items.find((i) => i.producto.id === idProducto)
      if (!item) return
      const nueva = item.cantidad + delta
      if (nueva <= 0) return this.quitar(idProducto)
      if (nueva > item.producto.stock) return
      item.cantidad = nueva
      guardar(this.items)
    },

    quitar(idProducto: number) {
      this.items = this.items.filter((i) => i.producto.id !== idProducto)
      guardar(this.items)
    },

    vaciar() {
      this.items = []
      this.avisos = []
      guardar(this.items)
    },

    abrir() {
      this.abierto = true
    },

    cerrar() {
      this.abierto = false
    },

    descartarAvisos() {
      this.avisos = []
    },

    // Compara cada producto guardado contra lo que hay hoy en la base de datos.
    // Avisa si una oferta terminó, si cambió el precio o si ya no hay existencias.
    async revalidar() {
      if (this.revisando || this.items.length === 0) return
      this.revisando = true
      const avisos: string[] = []
      const nuevos: ItemCarrito[] = []

      for (const item of this.items) {
        const actual = item.producto
        const r = await api.get(`/productos/${actual.id}`)

        if (!r.status) {
          if (r.status_code === 404) {
            avisos.push(`"${actual.nombre}" ya no está disponible y lo quitamos de tu carrito.`)
            continue
          }
          nuevos.push(item) // si falla la red, no tocamos el producto
          continue
        }

        const fresco = r.data as Producto
        const precioViejo = precioFinal(actual)
        const precioNuevo = precioFinal(fresco)

        if (actual.precioOferta != null && fresco.precioOferta == null) {
          avisos.push(`La oferta de "${fresco.nombre}" terminó. Ahora cuesta ${dinero(precioNuevo)}.`)
        } else if (precioViejo !== precioNuevo) {
          avisos.push(`El precio de "${fresco.nombre}" cambió de ${dinero(precioViejo)} a ${dinero(precioNuevo)}.`)
        }

        if (fresco.stock <= 0) {
          avisos.push(`"${fresco.nombre}" se quedó sin existencias y lo quitamos de tu carrito.`)
          continue
        }

        let cantidad = item.cantidad
        if (cantidad > fresco.stock) {
          cantidad = fresco.stock
          avisos.push(`Solo quedan ${fresco.stock} de "${fresco.nombre}"; ajustamos la cantidad.`)
        }

        nuevos.push({ producto: { ...fresco }, cantidad })
      }

      this.items = nuevos
      this.avisos = avisos
      guardar(this.items)
      this.revisando = false
    },
  },
})