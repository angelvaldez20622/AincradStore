import type { Producto } from '@/store/productos'
import type { DatosEnvio } from '@/store/pedidos'

// ---------- Dinero ----------
// Sin centavos: para precios de catálogo ($1,299)
export const mxn = new Intl.NumberFormat('es-MX', {
  style: 'currency',
  currency: 'MXN',
  maximumFractionDigits: 0,
})

// Con centavos: para totales y cobros ($1,299.50)
export const dinero = (n: number): string =>
  n.toLocaleString('es-MX', { style: 'currency', currency: 'MXN' })

// ---------- Ofertas ----------
type ConPrecio = Pick<Producto, 'precio' | 'precioOferta' | 'ofertaHasta'>

export function enOferta(p: ConPrecio): boolean {
  if (p.precioOferta == null || p.precioOferta >= p.precio) return false
  return !p.ofertaHasta || new Date(p.ofertaHasta) > new Date()
}

export const precioFinal = (p: ConPrecio): number => (enOferta(p) ? p.precioOferta! : p.precio)

export const porcentajeDescuento = (p: ConPrecio): number =>
  enOferta(p) ? Math.round((1 - p.precioOferta! / p.precio) * 100) : 0

// ---------- Fechas ----------
export function formatearFecha(iso: string | null | undefined): string {
  if (!iso) return ''
  return new Date(iso).toLocaleString('es-MX', { dateStyle: 'medium', timeStyle: 'short' })
}

// "Jueves", "Sábado"...
export function nombreDelDia(fecha = new Date()): string {
  const dia = fecha.toLocaleDateString('es-MX', { weekday: 'long' })
  return dia.charAt(0).toUpperCase() + dia.slice(1)
}

// Convierte milisegundos en "05:32:10"
export function cuentaRegresiva(ms: number): string {
  const total = Math.max(0, Math.floor(ms / 1000))
  const h = String(Math.floor(total / 3600)).padStart(2, '0')
  const m = String(Math.floor((total % 3600) / 60)).padStart(2, '0')
  const s = String(total % 60).padStart(2, '0')
  return `${h}:${m}:${s}`
}

// ---------- Etiquetas legibles ----------
export const etiquetaPago: Record<string, string> = {
  tarjeta: 'Tarjeta de crédito o débito',
  mercadopago: 'Mercado Pago',
  paypal: 'PayPal',
  transferencia: 'Transferencia (SPEI)',
}

export const etiquetaEnvio: Record<string, string> = {
  estandar: 'Paquetería estándar',
  express: 'Express',
  recoger: 'Recoger en persona',
}

// ---------- Validaciones ----------
export const esCorreoValido = (correo: string): boolean =>
  /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo.trim())

// ---------- Datos de envío guardados en este navegador (compradores sin sesión) ----------
const CLAVE_ENVIO = 'aincrad-envio'

export function leerEnvioLocal(): Partial<DatosEnvio> {
  try {
    const crudo = localStorage.getItem(CLAVE_ENVIO)
    return crudo ? (JSON.parse(crudo) as Partial<DatosEnvio>) : {}
  } catch {
    return {}
  }
}

export function guardarEnvioLocal(datos: DatosEnvio): void {
  try {
    localStorage.setItem(CLAVE_ENVIO, JSON.stringify(datos))
  } catch {
    // sin almacenamiento disponible: simplemente no se recuerda
  }
}

// ---------- Utilidades generales ----------
// Retrasa una función hasta que pasen `ms` sin llamarla (útil en buscadores)
export function debounce<A extends unknown[]>(fn: (...args: A) => void, ms = 300) {
  let temporizador: ReturnType<typeof setTimeout> | undefined
  return (...args: A) => {
    clearTimeout(temporizador)
    temporizador = setTimeout(() => fn(...args), ms)
  }
}