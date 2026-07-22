import { deducirEtapa, clasificarDesviacion } from '../../src/lib/utils/etapa'

// Regla: una subtarea se marca automáticamente "pendiente de clasificación"
// cuando etapa_id IS NULL (fuera de cualquier ventana).
// La clasificación (atraso vs reapertura_madurez) es manual.
// Este test valida la DETECCIÓN, no la clasificación.

const ETAPAS = [
  { id: 'e1', numero: 1, fecha_inicio: '2024-05-01', fecha_fin: '2024-07-31' },
  { id: 'e2', numero: 2, fecha_inicio: '2024-08-01', fecha_fin: '2024-10-31' },
]

describe('detección de desviación', () => {
  test('subtarea del seed con fecha 2024-12-10 → fuera de rango (etapa null)', () => {
    // La Etapa 3 no existe en este test; simula el caso del seed donde
    // etapa_id resultaría NULL.
    const etapa = deducirEtapa('2024-12-10', ETAPAS)
    expect(etapa).toBeNull()
  })

  test('subtarea en etapa correcta no es desviación', () => {
    const res = clasificarDesviacion('2024-05-10', ETAPAS, 'e1')
    expect(res).toBe('dentro')
  })

  test('subtarea retrasada que cayó en etapa posterior', () => {
    // Planeada para e1 pero ejecutada en e2
    const res = clasificarDesviacion('2024-09-01', ETAPAS, 'e1')
    expect(res).toBe('etapa_distinta')
  })

  test('subtarea fuera de toda etapa siempre necesita clasificación', () => {
    const res = clasificarDesviacion('2025-06-01', ETAPAS, 'e2')
    expect(res).toBe('fuera_de_rango')
  })

  test('la detección es invariante al orden en que se pasan las etapas', () => {
    const invertidas = [...ETAPAS].reverse()
    expect(deducirEtapa('2024-06-01', invertidas)?.id).toBe('e1')
    expect(deducirEtapa('2024-09-01', invertidas)?.id).toBe('e2')
  })

  test('fecha límite exacta de etapa no es desviación', () => {
    expect(clasificarDesviacion('2024-07-31', ETAPAS, 'e1')).toBe('dentro')
    expect(clasificarDesviacion('2024-08-01', ETAPAS, 'e2')).toBe('dentro')
  })
})
