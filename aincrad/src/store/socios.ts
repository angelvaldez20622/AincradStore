import { defineStore } from 'pinia'
import { APIManager } from '@/utils/api'
import type { response } from '@/utils/responseInterface'

const api = new APIManager()

export interface SolicitudSocio {
  id: number
  idUsuario: number
  nombre: string
  correo: string
  motivo: string
  estado: 'pendiente' | 'aprobada' | 'rechazada'
  fechaSolicitud: string
  fechaResolucion: string | null
}

export const useSociosStore = defineStore('Socios', {
  state: () => ({
    MiSolicitud: null as SolicitudSocio | null,
    Solicitudes: [] as SolicitudSocio[],
  }),

  actions: {
    async getMiSolicitud(): Promise<response> {
      const data = await api.get('/socios/solicitud/mia')
      if (data.status) {
        this.MiSolicitud = (data.data as SolicitudSocio | null) ?? null
        return data
      }
      return data
    },

    async enviarSolicitud(motivo: string): Promise<response> {
      const data = await api.post('/socios/solicitud', { motivo })
      if (data.status) await this.getMiSolicitud()
      return data
    },

    async getSolicitudes(estado = ''): Promise<response> {
      const data = await api.get(`/socios/solicitudes${estado ? `?estado=${estado}` : ''}`)
      if (data.status) {
        this.Solicitudes = data.data as SolicitudSocio[]
        return data
      }
      return data
    },

    async resolverSolicitud(id: number, aprobar: boolean): Promise<response> {
      return api.put(`/socios/solicitudes/${id}`, { aprobar })
    },
  },
})