// Espejo en TypeScript de la función SQL deducir_etapa().
// Se usa en tests y para validaciones client-side sin ir a la DB.

export interface Etapa {
  id: string
  numero: number
  fecha_inicio: string  // YYYY-MM-DD
  fecha_fin: string     // YYYY-MM-DD
}

/**
 * Dada una fecha y las etapas de un proyecto, devuelve la etapa que
 * contiene esa fecha (primera que aplique por número), o null si
 * ninguna la contiene ("fuera de rango").
 *
 * La misma lógica corre en el trigger SQL de Postgres, pero aquí la
 * tenemos testeada en JS para validaciones y tests de negocio.
 */
export function deducirEtapa(fecha: string, etapas: Etapa[]): Etapa | null {
  const d = new Date(fecha)
  const sorted = [...etapas].sort((a, b) => a.numero - b.numero)
  for (const etapa of sorted) {
    const inicio = new Date(etapa.fecha_inicio)
    const fin = new Date(etapa.fecha_fin)
    if (d >= inicio && d <= fin) return etapa
  }
  return null
}

/**
 * Clasifica si una subtarea está dentro o fuera de su etapa esperada.
 * "Fuera de rango" = etapasDeducida es null.
 * "Desviación" = la etapa deducida es distinta a la etapa esperada.
 */
export type ClasificacionDesviacion =
  | 'dentro'            // fecha dentro de la etapa esperada
  | 'fuera_de_rango'    // ninguna etapa la contiene
  | 'etapa_distinta'    // cae en una etapa pero no la esperada

export function clasificarDesviacion(
  fecha: string,
  etapas: Etapa[],
  etapaEsperadaId?: string | null,
): ClasificacionDesviacion {
  const etapaDeducida = deducirEtapa(fecha, etapas)
  if (!etapaDeducida) return 'fuera_de_rango'
  if (!etapaEsperadaId) return 'dentro'
  return etapaDeducida.id === etapaEsperadaId ? 'dentro' : 'etapa_distinta'
}
