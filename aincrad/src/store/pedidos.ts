import { defineStore } from 'pinia'
import { APIManager } from '@/utils/api'
import type { response } from '@/utils/responseInterface'

const api = new APIManager()

export interface PedidoItem {
  idProducto: number
  nombre: string
  precio: number
  cantidad: number
}

export interface Pedido {
  numero: string
  idUsuario: number | null
  correo: string
  nombre: string
  telefono: string
  direccion: string
  ciudad: string
  estadoEnvio: string
  cp: string
  metodoEnvio: string
  costoEnvio: number
  subtotal: number
  descuento: number
  cuponCodigo: string | null
  total: number
  metodoPago: string
  estado: string
  creado: string
  articulos: number
  items: PedidoItem[]
}

export interface DatosEnvio {
  telefono: string
  direccion: string
  ciudad: string
  estadoEnvio: string
  cp: string
}

export interface LineaPedido {
  id: number
  cantidad: number
}

export interface PedidoCotizar {
  items: LineaPedido[]
  metodoEnvio: string
  cupon: string | null
  correo: string
}

export interface Cotizacion {
  subtotal: number
  descuento: number
  costoEnvio: number
  total: number
  cupon: string | null
  mensaje: string | null
  envioGratisDesde: number
}

export interface PedidoCrear {
  correo: string
  nombre: string
  telefono: string
  direccion: string
  ciudad: string
  estadoEnvio: string
  cp: string
  metodoEnvio: string
  metodoPago: string
  cupon: string | null
  items: LineaPedido[]
}

export const usePedidosStore = defineStore('Pedidos', {
  actions: {
    cotizar(datos: PedidoCotizar): Promise<response> {
      return api.post('/pedidos/cotizar', datos)
    },
    crear(datos: PedidoCrear): Promise<response> {
      return api.post('/pedidos', datos)
    },
    obtener(numero: string, correo = ''): Promise<response> {
      return api.get(`/pedidos/${numero}?correo=${encodeURIComponent(correo)}`)
    },
    mis(): Promise<response> {
      return api.get('/pedidos/mis')
    },
    datosEnvio(): Promise<response> {
      return api.get('/pedidos/datos-envio')
    },
    pagar(numero: string): Promise<response> {
      return api.post(`/pedidos/${numero}/pagar`, {})
    },
  },
})