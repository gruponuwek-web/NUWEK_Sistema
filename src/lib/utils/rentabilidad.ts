export interface SubtareaRentabilidad {
  tiempo_invertido: number | null
  tarifa_historica: number | null
}

export interface ViaticosItem {
  monto: number
}

/**
 * Calcula el margen de un proyecto.
 * Margen = Precio − (Viáticos + Σ(horas × tarifa histórica))
 *
 * - Usa tarifa_historica de cada subtarea para no verse afectada
 *   por cambios futuros de tarifa (inmutable una vez registrada).
 * - Subtareas sin tiempo o sin tarifa se ignoran en el cálculo.
 */
export function calcularRentabilidad(params: {
  precioTotal: number
  subtareas: SubtareaRentabilidad[]
  viaticos: ViaticosItem[]
}): {
  precioTotal: number
  costoHoras: number
  totalViaticos: number
  margen: number
  margenPct: number
} {
  const costoHoras = params.subtareas.reduce((acc, s) => {
    if (s.tiempo_invertido == null || s.tarifa_historica == null) return acc
    return acc + s.tiempo_invertido * s.tarifa_historica
  }, 0)

  const totalViaticos = params.viaticos.reduce((acc, v) => acc + v.monto, 0)
  const margen = params.precioTotal - totalViaticos - costoHoras
  const margenPct = params.precioTotal > 0 ? (margen / params.precioTotal) * 100 : 0

  return {
    precioTotal: params.precioTotal,
    costoHoras: Math.round(costoHoras * 100) / 100,
    totalViaticos: Math.round(totalViaticos * 100) / 100,
    margen: Math.round(margen * 100) / 100,
    margenPct: Math.round(margenPct * 10) / 10,
  }
}
