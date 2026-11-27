import { defineStore } from 'pinia'
import { APIManager, CLAVE_TOKEN } from '@/utils/api'
import type { response } from '@/utils/responseInterface'

const api = new APIManager()

export interface UsuarioSesion {
  id: number
  nombre: string
  correo: string
  rol: string
}

interface AuthRespuesta {
  token: string
  usuario: UsuarioSesion
}

function leerToken(): string | null {
  try {
    return localStorage.getItem(CLAVE_TOKEN)
  } catch {
    return null
  }
}

function guardarToken(token: string | null) {
  try {
    if (token) localStorage.setItem(CLAVE_TOKEN, token)
    else localStorage.removeItem(CLAVE_TOKEN)
  } catch {
    // sin almacenamiento: la sesión dura solo mientras la página esté abierta
  }
}

export const useAuthStore = defineStore('Auth', {
  state: () => ({
    token: leerToken() as string | null,
    usuario: null as UsuarioSesion | null,
    modalAbierto: false,
    modoModal: 'login' as 'login' | 'registro',
  }),

  getters: {
    autenticado: (state): boolean => !!state.token && !!state.usuario,
    nombreMostrado: (state): string => state.usuario?.nombre ?? 'Guest',
    rolEtiqueta: (state): string => {
      const etiquetas: Record<string, string> = {
        admin: 'Administrador',
        socio: 'Socio',
        cliente: 'Cliente',
      }
      return etiquetas[state.usuario?.rol ?? ''] ?? 'Cliente'
    },
  },

  actions: {
    async login(correo: string, password: string): Promise<response> {
      const data = await api.post('/auth/login', { correo, password })
      if (data.status) this.iniciar(data.data as AuthRespuesta)
      return data
    },

    async registrar(nombre: string, correo: string, password: string): Promise<response> {
      const data = await api.post('/auth/registro', { nombre, correo, password })
      if (data.status) this.iniciar(data.data as AuthRespuesta)
      return data
    },

    // Se llama al abrir la página: si había sesión guardada, la valida con el backend
    async cargarSesion(): Promise<void> {
      if (!this.token) return
      const data = await api.get('/auth/perfil')
      if (data.status) {
        const respuesta = data.data as AuthRespuesta
        this.token = respuesta.token
        this.usuario = respuesta.usuario
        guardarToken(respuesta.token)
      } else if (data.status_code === 401) {
        this.cerrarSesion()
      }
    },

    iniciar(respuesta: AuthRespuesta) {
      this.token = respuesta.token
      this.usuario = respuesta.usuario
      guardarToken(respuesta.token)
      this.modalAbierto = false
    },

    cerrarSesion() {
      this.token = null
      this.usuario = null
      guardarToken(null)
    },

    abrirModal(modo: 'login' | 'registro' = 'login') {
      this.modoModal = modo
      this.modalAbierto = true
    },

    cerrarModal() {
      this.modalAbierto = false
    },
  },
})