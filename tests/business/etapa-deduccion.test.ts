import { deducirEtapa, clasificarDesviacion, type Etapa } from '../../src/lib/utils/etapa'

const ETAPAS: Etapa[] = [
  { id: 'e1', numero: 1, fecha_inicio: '2024-05-01', fecha_fin: '2024-07-31' },
  { id: 'e2', numero: 2, fecha_inicio: '2024-08-01', fecha_fin: '2024-10-31' },
  { id: 'e3', numero: 3, fecha_inicio: '2024-11-01', fecha_fin: '2025-01-31' },
]

describe('deducirEtapa', () => {
  test('fecha en el centro de Etapa 1', () => {
    expect(deducirEtapa('2024-06-15', ETAPAS)?.id).toBe('e1')
  })

  test('fecha en el centro de Etapa 2', () => {
    expect(deducirEtapa('2024-09-10', ETAPAS)?.id).toBe('e2')
  })

  test('fecha en el centro de Etapa 3', () => {
    expect(deducirEtapa('2024-12-25', ETAPAS)?.id).toBe('e3')
  })

  test('fecha exactamente en el límite inicial de Etapa 1', () => {
    expect(deducirEtapa('2024-05-01', ETAPAS)?.id).toBe('e1')
  })

  test('fecha exactamente en el límite final de Etapa 1', () => {
    expect(deducirEtapa('2024-07-31', ETAPAS)?.id).toBe('e1')
  })

  test('fecha exactamente en el límite inicial de Etapa 2', () => {
    expect(deducirEtapa('2024-08-01', ETAPAS)?.id).toBe('e2')
  })

  test('fecha anterior a todas las etapas → null (fuera de rango)', () => {
    expect(deducirEtapa('2024-04-30', ETAPAS)).toBeNull()
  })

  test('fecha posterior a todas las etapas → null (fuera de rango)', () => {
    expect(deducirEtapa('2025-02-01', ETAPAS)).toBeNull()
  })

  test('fecha entre dos etapas (si hubiera gap) → null', () => {
    // Las etapas del seed son contiguas; probamos con un gap artificial
    const conGap: Etapa[] = [
      { id: 'a', numero: 1, fecha_inicio: '2024-01-01', fecha_fin: '2024-03-31' },
      { id: 'b', numero: 2, fecha_inicio: '2024-05-01', fecha_fin: '2024-07-31' },
    ]
    expect(deducirEtapa('2024-04-15', conGap)).toBeNull()
  })

  test('sin etapas → null', () => {
    expect(deducirEtapa('2024-06-01', [])).toBeNull()
  })
})

describe('clasificarDesviacion', () => {
  test('fecha dentro de la etapa esperada → dentro', () => {
    expect(clasificarDesviacion('2024-06-01', ETAPAS, 'e1')).toBe('dentro')
  })

  test('fecha en etapa 2 pero esperada es etapa 1 → etapa_distinta', () => {
    expect(clasificarDesviacion('2024-09-01', ETAPAS, 'e1')).toBe('etapa_distinta')
  })

  test('fecha fuera de cualquier etapa → fuera_de_rango', () => {
    expect(clasificarDesviacion('2025-03-01', ETAPAS, 'e3')).toBe('fuera_de_rango')
  })

  test('sin etapa esperada y fecha válida → dentro', () => {
    expect(clasificarDesviacion('2024-06-01', ETAPAS, null)).toBe('dentro')
  })
})
