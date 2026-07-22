-- ============================================================
-- MIGRACIÓN 7: Vistas KPI
-- Los KPIs se calculan a partir de la estructura del modelo,
-- sin reportes manuales aparte.
-- ============================================================

-- ── RENTABILIDAD POR PROYECTO ────────────────────────────────
-- Margen = Precio − (Viáticos + Σ(horas × tarifa histórica))
CREATE OR REPLACE VIEW v_rentabilidad AS
SELECT
  p.id                                                          AS proyecto_id,
  p.nombre,
  p.cliente_id,
  p.precio_total,
  COALESCE(viat.total_viaticos, 0)                             AS total_viaticos,
  COALESCE(horas.costo_horas, 0)                               AS costo_horas,
  p.precio_total
    - COALESCE(viat.total_viaticos, 0)
    - COALESCE(horas.costo_horas, 0)                           AS margen
FROM proyectos p
LEFT JOIN (
  SELECT t.frente_id, SUM(tv.monto) AS total_viaticos
  FROM tareas t
  JOIN tarea_viaticos tv ON tv.tarea_id = t.id
  GROUP BY t.frente_id
) viat_f ON FALSE  -- placeholder; join real abajo
LEFT JOIN LATERAL (
  SELECT SUM(tv.monto) AS total_viaticos
  FROM frentes f
  JOIN tareas t ON t.frente_id = f.id
  JOIN tarea_viaticos tv ON tv.tarea_id = t.id
  WHERE f.proyecto_id = p.id
) viat ON TRUE
LEFT JOIN LATERAL (
  SELECT SUM(s.tiempo_invertido * s.tarifa_historica) AS costo_horas
  FROM frentes f
  JOIN tareas t ON t.frente_id = f.id
  JOIN subtareas s ON s.tarea_id = t.id
  WHERE f.proyecto_id = p.id
    AND s.tiempo_invertido IS NOT NULL
    AND s.tarifa_historica IS NOT NULL
) horas ON TRUE;

-- ── COBRANZA ─────────────────────────────────────────────────
CREATE OR REPLACE VIEW v_cobranza AS
SELECT
  pp.id,
  pp.proyecto_id,
  p.nombre                                           AS proyecto_nombre,
  p.cliente_id,
  pp.fecha_esperada,
  pp.monto,
  pp.fecha_pagado,
  pp.referencia,
  CASE
    WHEN pp.fecha_pagado IS NOT NULL                 THEN 'pagado'
    WHEN pp.fecha_esperada < CURRENT_DATE            THEN 'vencido'
    ELSE 'pendiente'
  END                                                AS estado_pago
FROM proyecto_pagos pp
JOIN proyectos p ON p.id = pp.proyecto_id;

-- ── AVANCE POR ETAPA ─────────────────────────────────────────
CREATE OR REPLACE VIEW v_avance_etapa AS
SELECT
  e.id                                               AS etapa_id,
  e.proyecto_id,
  e.nombre                                           AS etapa_nombre,
  e.numero,
  e.fecha_inicio,
  e.fecha_fin,
  COUNT(s.id)                                        AS total_subtareas,
  COUNT(s.id) FILTER (WHERE s.completado)            AS completadas,
  ROUND(
    100.0 * COUNT(s.id) FILTER (WHERE s.completado)
    / NULLIF(COUNT(s.id), 0), 1
  )                                                  AS pct_completado
FROM etapas e
LEFT JOIN subtareas s ON s.etapa_id = e.id
GROUP BY e.id, e.proyecto_id, e.nombre, e.numero, e.fecha_inicio, e.fecha_fin;

-- ── OCUPACIÓN PERSONAL ───────────────────────────────────────
CREATE OR REPLACE VIEW v_ocupacion_personal AS
SELECT
  p.id                                               AS persona_id,
  p.nombre,
  p.rol_nuwek,
  SUM(s.tiempo_invertido) FILTER (
    WHERE s.fecha >= DATE_TRUNC('month', CURRENT_DATE)::DATE
      AND s.fecha <  (DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month')::DATE
  )                                                  AS horas_mes_actual,
  COUNT(DISTINCT s.id) FILTER (
    WHERE s.completado = FALSE
  )                                                  AS subtareas_pendientes
FROM personas p
LEFT JOIN subtareas s ON s.persona_principal_id = p.id
WHERE p.tipo = 'nuwek'
GROUP BY p.id, p.nombre, p.rol_nuwek;

-- ── CUMPLIMIENTO POR ETAPA ───────────────────────────────────
CREATE OR REPLACE VIEW v_cumplimiento_etapa AS
SELECT
  e.id                                               AS etapa_id,
  e.proyecto_id,
  e.nombre                                           AS etapa_nombre,
  e.numero,
  e.fecha_fin,
  COUNT(s.id)                                        AS total,
  COUNT(s.id) FILTER (WHERE s.completado AND s.fecha <= e.fecha_fin)
                                                     AS en_tiempo,
  COUNT(s.id) FILTER (WHERE s.desviacion_tipo = 'atraso')
                                                     AS atrasos,
  COUNT(s.id) FILTER (WHERE s.desviacion_tipo = 'atraso'
                       AND s.desviacion_responsable = 'cliente')
                                                     AS atrasos_cliente,
  ROUND(
    100.0
    * COUNT(s.id) FILTER (WHERE s.completado AND s.fecha <= e.fecha_fin)
    / NULLIF(COUNT(s.id), 0), 1
  )                                                  AS pct_en_tiempo
FROM etapas e
LEFT JOIN subtareas s ON s.etapa_id = e.id
GROUP BY e.id, e.proyecto_id, e.nombre, e.numero, e.fecha_fin;

-- ── COSTO POR FRENTE ─────────────────────────────────────────
CREATE OR REPLACE VIEW v_costo_frente AS
SELECT
  f.id                                               AS frente_id,
  f.proyecto_id,
  f.nombre                                           AS frente_nombre,
  COALESCE(SUM(s.tiempo_invertido * s.tarifa_historica), 0)
                                                     AS costo_horas,
  COALESCE(SUM(s.tiempo_invertido), 0)               AS horas_total
FROM frentes f
LEFT JOIN tareas t ON t.frente_id = f.id
LEFT JOIN subtareas s ON s.tarea_id = t.id
  AND s.tiempo_invertido IS NOT NULL
  AND s.tarifa_historica IS NOT NULL
GROUP BY f.id, f.proyecto_id, f.nombre;
