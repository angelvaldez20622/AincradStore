import type { response } from '@/utils/responseInterface'
export const CLAVE_TOKEN = 'aincrad-token'

function leerToken(): string | null {
  try {
    return localStorage.getItem(CLAVE_TOKEN)
  } catch {
    return null
  }
}
// Todas las rutas se piden bajo /api (el proxy de vite.config.js las manda al backend de C#).
// Nunca lanza excepciones: siempre devuelve { status, data, message, status_code }.
export class APIManager {
  private baseUrl: string = import.meta.env.VITE_API_URL ?? '/api'

  private async request<T = any>(
    method: string,
    url: string,
    body?: unknown,
    esFormData = false,
  ): Promise<response<T>> {
    try {
      const headers: Record<string, string> = {}
      if (body !== undefined && !esFormData) headers['Content-Type'] = 'application/json'
      const token = leerToken()
      if (token) headers['Authorization'] = `Bearer ${token}`

      const res = await fetch(`${this.baseUrl}${url}`, {
        method,
        headers,
        body: body === undefined ? undefined : esFormData ? (body as FormData) : JSON.stringify(body),
      })

      const texto = await res.text()
      let json: any = null
      try {
        json = texto ? JSON.parse(texto) : null
      } catch {
        json = null // respuesta no JSON (ej. página de error del proxy)
      }

      if (res.ok) {
        return { status: true, data: json as T, message: '', status_code: res.status }
      }
      return {
        status: false,
        data: null as T,
        message: json?.mensaje ?? json?.title ?? `Error ${res.status}`,
        status_code: res.status,
      }
    } catch (error: unknown) {
      return {
        status: false,
        data: null as T,
        message: error instanceof Error ? error.message : String(error),
        status_code: 500,
      }
    }
  }

  get<T = any>(url: string) {
    return this.request<T>('GET', url)
  }

  post<T = any>(url: string, body?: unknown) {
    return this.request<T>('POST', url, body ?? {})
  }

  put<T = any>(url: string, body?: unknown) {
    return this.request<T>('PUT', url, body ?? {})
  }

  delete<T = any>(url: string) {
    return this.request<T>('DELETE', url)
  }

  // Para enviar archivos/imágenes (FormData)
  post_imag<T = any>(url: string, formData: FormData) {
    return this.request<T>('POST', url, formData, true)
  }
}
