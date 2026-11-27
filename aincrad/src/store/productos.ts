import { defineStore } from 'pinia'
import { APIManager } from '@/utils/api'
import type { response } from '@/utils/responseInterface'

const api = new APIManager()

export interface ProductoImagen {
  id: number
  url: string
  orden: number
}

export interface Producto {
  id: number
  nombre: string
  descripcion: string
  caracteristicas: string | null
  idCategoria: number
  categoria: string
  idVendedor: number | null
  condicion: 'Nuevo' | 'Original' | 'Reconstruido'
  conectividad: string | null
  precio: number
  precioOferta: number | null
  ofertaHasta: string | null
  stock: number
  ventas: number
  calificacionPromedio: number
  totalResenas: number
  imagenUrl: string | null // la primera imagen (resumen)
  plataformas: string | null
  imagenes: ProductoImagen[] // todas, solo vienen en el detalle
}

export interface ProductoGuardar {
  nombre: string
  descripcion: string
  caracteristicas: string | null
  idCategoria: number
  condicion: 'Nuevo' | 'Original' | 'Reconstruido'
  conectividad: string | null
  precio: number
  precioOferta: number | null
  ofertaHasta: string | null
  stock: number
  plataformas: number[]
}

export interface CatalogoItem {
  id: number
  nombre: string
}

export type FiltroProductos = {
  buscar?: string
  idCategoria?: number | null
  idPlataforma?: number | null
  condicion?: string
  precioMin?: number | null
  precioMax?: number | null
  soloOferta?: boolean
  orden?: 'precio_asc' | 'precio_desc' | 'vendidos' | 'novedades'
}

export const useProductosStore = defineStore('Productos', {
  state: () => ({
    ListadoProductos: [] as Producto[],
    Producto: {} as Producto,
    Relacionados: [] as Producto[],
    Gestion: [] as Producto[],
    Categorias: [] as CatalogoItem[],
    Plataformas: [] as CatalogoItem[],
  }),

  actions: {
    async getListadoProductos(filtro: FiltroProductos = {}): Promise<response> {
      const qs = new URLSearchParams()
      for (const [clave, valor] of Object.entries(filtro)) {
        if (valor !== undefined && valor !== null && valor !== '') qs.append(clave, String(valor))
      }
      const consulta = qs.toString()
      const data = await api.get(`/productos${consulta ? `?${consulta}` : ''}`)
      if (data.status) {
        this.ListadoProductos = data.data as Producto[]
        return data
      }
      return data
    },

    async getProducto(id: number): Promise<response> {
      this.Producto = {} as Producto // evita mostrar el producto anterior mientras carga
      const data = await api.get(`/productos/${id}`)
      if (data.status) {
        this.Producto = data.data as Producto
        return data
      }
      return data
    },

    async getRelacionados(idCategoria: number, idExcluir: number): Promise<response> {
      const data = await api.get(`/productos?idCategoria=${idCategoria}`)
      if (data.status) {
        this.Relacionados = (data.data as Producto[]).filter((p) => p.id !== idExcluir).slice(0, 4)
      }
      return data
    },
    
    async getOfertasDia(): Promise<response> {
      return api.get(`/ofertas/hoy`)
    },

    async getCategorias(): Promise<response> {
      const data = await api.get(`/catalogos/categorias`)
      if (data.status) {
        this.Categorias = data.data as CatalogoItem[]
        return data
      }
      return data
    },

    async getPlataformas(): Promise<response> {
      const data = await api.get(`/catalogos/plataformas`)
      if (data.status) {
        this.Plataformas = data.data as CatalogoItem[]
        return data
      }
      return data
    },

    // ---- Socios y administradores ----

    async getMisProductos(): Promise<response> {
      const data = await api.get(`/productos/mios`)
      if (data.status) {
        this.Gestion = data.data as Producto[]
        return data
      }
      return data
    },

    // Sin id crea (la respuesta trae { id }); con id actualiza
    async guardarProducto(datos: ProductoGuardar, id?: number): Promise<response> {
      return id ? api.put(`/productos/${id}`, datos) : api.post(`/productos`, datos)
    },

    async eliminarProducto(id: number): Promise<response> {
      return api.delete(`/productos/${id}`)
    },

    async subirImagenes(idProducto: number, archivos: File[]): Promise<response> {
      const form = new FormData()
      archivos.forEach((archivo) => form.append('archivos', archivo))
      return api.post_imag(`/productos/${idProducto}/imagenes`, form)
    },

    async eliminarImagen(idImagen: number): Promise<response> {
      return api.delete(`/productos/imagenes/${idImagen}`)
    },

    async imagenPrincipal(idImagen: number): Promise<response> {
      return api.put(`/productos/imagenes/${idImagen}/principal`, {})
    },
  },
})