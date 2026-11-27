import { defineStore } from 'pinia'
import { APIManager } from '@/utils/api'
import type { response } from '@/utils/responseInterface'

const api = new APIManager()

export interface OfertaAdmin {
  id: number
  diaSemana: number // 0 = lunes ... 6 = domingo
  idProducto: number
  producto: string
  precio: number
  stock: number
  porcentaje: number
  orden: number
  activo: number
  imagenUrl: string | null
  precioConOferta: number
  productoImagen: string | null
}

export interface OfertaGuardar {
  diaSemana: number
  idProducto: number
  porcentaje: number
  orden: number
  activo: boolean
}

export const useOfertasStore = defineStore('Ofertas', {
  state: () => ({
    Lista: [] as OfertaAdmin[],
  }),

  actions: {
    async listar(): Promise<response> {
      const data = await api.get('/ofertas')
      if (data.status) this.Lista = data.data as OfertaAdmin[]
      return data
    },

    // Sin id crea (responde { id }); con id actualiza
    guardar(datos: OfertaGuardar, id?: number): Promise<response> {
      return id ? api.put(`/ofertas/${id}`, datos) : api.post('/ofertas', datos)
    },

    eliminar(id: number): Promise<response> {
      return api.delete(`/ofertas/${id}`)
    },

    subirImagen(id: number, archivo: File): Promise<response> {
      const form = new FormData()
      form.append('archivo', archivo)
      return api.post_imag(`/ofertas/${id}/imagen`, form)
    },

    quitarImagen(id: number): Promise<response> {
      return api.delete(`/ofertas/${id}/imagen`)
    },
  },
})