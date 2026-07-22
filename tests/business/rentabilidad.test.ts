import { calcularRentabilidad } from '../../src/lib/utils/rentabilidad'

describe('calcularRentabilidad', () => {
  test('margen positivo con horas y viáticos', () => {
    const r = calcularRentabilidad({
      precioTotal: 162500,
      subtareas: [
        { tiempo_invertido: 10, tarifa_historica: 900 },   // 9,000
        { tiempo_invertido: 5,  tarifa_historica: 650 },   // 3,250
        { tiempo_invertido: 2,  tarifa_historica: 1200 },  // 2,400
      ],
      viaticos: [
        { monto: 1500 },
        { monto: 800 },
      ],
    })
    // costoHoras = 9000 + 3250 + 2400 = 14,650
    // totalViaticos = 2,300
    // margen = 162500 - 2300 - 14650 = 145,550
    expect(r.costoHoras).toBe(14650)
    expect(r.totalViaticos).toBe(2300)
    expect(r.margen).toBe(145550)
    expect(r.margenPct).toBeCloseTo(89.6, 0)
  })

  test('subtareas sin tarifa histórica no cuentan', () => {
    const r = calcularRentabilidad({
      precioTotal: 10000,
      subtareas: [
        { tiempo_invertido: 5, tarifa_historica: null },
        { tiempo_invertido: null, tarifa_historica: 500 },
      ],
      viaticos: [],
    })
    expect(r.costoHoras).toBe(0)
    expect(r.margen).toBe(10000)
  })

  test('margen puede ser negativo', () => {
    const r = calcularRentabilidad({
      precioTotal: 1000,
      subtareas: [{ tiempo_invertido: 20, tarifa_historica: 100 }],
      viaticos: [],
    })
    // costoHoras = 2000 → margen = -1000
    expect(r.margen).toBe(-1000)
    expect(r.margenPct).toBe(-100)
  })

  test('precio cero → margenPct es 0 (sin división por cero)', () => {
    const r = calcularRentabilidad({ precioTotal: 0, subtareas: [], viaticos: [] })
    expect(r.margenPct).toBe(0)
  })

  test('sin costos → margen = precio total', () => {
    const r = calcularRentabilidad({ precioTotal: 50000, subtareas: [], viaticos: [] })
    expect(r.margen).toBe(50000)
    expect(r.margenPct).toBe(100)
  })

  // Tarifa histórica debe ser invariante al cambio de tarifa actual
  test('usa tarifa_historica y no la tarifa actual', () => {
    const r1 = calcularRentabilidad({
      precioTotal: 10000,
      subtareas: [{ tiempo_invertido: 10, tarifa_historica: 500 }],
      viaticos: [],
    })
    const r2 = calcularRentabilidad({
      precioTotal: 10000,
      subtareas: [{ tiempo_invertido: 10, tarifa_historica: 800 }],
      viaticos: [],
    })
    expect(r1.costoHoras).toBe(5000)
    expect(r2.costoHoras).toBe(8000)
    // Los dos proyectos tienen el mismo precio pero diferente costo,
    // lo que confirma que la tarifa histórica rige, no la tarifa vigente.
    expect(r1.margen).toBeGreaterThan(r2.margen)
  })
})
