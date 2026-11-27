import { defineStore } from 'pinia'
import { APIManager } from '@/utils/api'
import type { response } from '@/utils/responseInterface'

const api = new APIManager()

export interface Resena {
  id: number
  idUsuario: number
  autor: string
  calificacion: number
  comentario: string | null
  creado: string
  actualizado: string
  esMia: number
}

export interface ResenasRespuesta {
  resenas: Resena[]
  distribucion: number[] // posición 0 = 1 estrella ... posición 4 = 5 estrellas
}

export interface MiResena {
  compro: number
  id: number | null
  calificacion: number | null
  comentario: string | null
}

export interface ResumenResenas {
  promedio: number
  total: number
}

export const useResenasStore = defineStore('Resenas', {
  actions: {
    listar(idProducto: number): Promise<response> {
      return api.get(`/productos/${idProducto}/resenas`)
    },

    mia(idProducto: number): Promise<response> {
      return api.get(`/productos/${idProducto}/resenas/mia`)
    },

    // Crea o actualiza mi reseña; responde con el nuevo promedio y total
    guardar(idProducto: number, calificacion: number, comentario: string): Promise<response> {
      return api.put(`/productos/${idProducto}/resenas`, { calificacion, comentario })
    },

    eliminar(id: number): Promise<response> {
      return api.delete(`/resenas/${id}`)
    },
  },
})