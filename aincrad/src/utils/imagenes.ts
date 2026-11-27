// Cloudinary entrega cada imagen ya redimensionada y optimizada (formato y calidad
// automáticos) si se lo pedimos en la URL. Así las tarjetas cargan imágenes ligeras.
export function imagenOptimizada(url: string, ancho: number): string {
  if (!url.includes('res.cloudinary.com') || !url.includes('/upload/')) return url
  return url.replace('/upload/', `/upload/f_auto,q_auto,w_${ancho}/`)
}