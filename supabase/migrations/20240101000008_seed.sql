-- ============================================================
-- MIGRACIÓN 8: Seed — Datos de ejemplo
-- Un cliente de Marketing con proyecto real de 6 meses.
-- ============================================================

-- ── 1. PERSONAS NUWEK ────────────────────────────────────────
INSERT INTO personas (id, tipo, rol_nuwek, nombre, email, tarifa_hora) VALUES
  ('11111111-0000-0000-0000-000000000001', 'nuwek', 'direccion',    'Ana Dirección',      'ana@nuwek.mx',     1200),
  ('11111111-0000-0000-0000-000000000002', 'nuwek', 'coordinacion', 'Luis Coordinación',  'luis@nuwek.mx',     900),
  ('11111111-0000-0000-0000-000000000003', 'nuwek', 'operativo',    'Sofía Operativa',    'sofia@nuwek.mx',    650);

-- Tarifas históricas (snapshot a ene 2024)
INSERT INTO tarifas_historico (persona_id, tarifa_hora, vigente_desde) VALUES
  ('11111111-0000-0000-0000-000000000001', 1200, '2024-01-01'),
  ('11111111-0000-0000-0000-000000000002',  900, '2024-01-01'),
  ('11111111-0000-0000-0000-000000000003',  650, '2024-01-01');

-- ── 2. SERVICIO MARKETING — versión 1 ────────────────────────
INSERT INTO servicios (id, nombre, descripcion) VALUES
  ('22222222-0000-0000-0000-000000000001', 'Marketing', 'Servicio de marketing digital integral');

INSERT INTO servicio_versiones (id, servicio_id, version, notas) VALUES
  ('22222222-0000-0000-0000-000000000002', '22222222-0000-0000-0000-000000000001', 1, 'Versión inicial');

-- Frentes de Marketing (8 frentes según el modelo)
INSERT INTO servicio_frentes_plantilla (id, version_id, nombre, orden) VALUES
  ('33333333-0000-0000-0000-000000000001', '22222222-0000-0000-0000-000000000002', 'Onboarding',            1),
  ('33333333-0000-0000-0000-000000000002', '22222222-0000-0000-0000-000000000002', 'Estrategia Digital',    2),
  ('33333333-0000-0000-0000-000000000003', '22222222-0000-0000-0000-000000000002', 'Levantamientos',        3),
  ('33333333-0000-0000-0000-000000000004', '22222222-0000-0000-0000-000000000002', 'Implementación',        4),
  ('33333333-0000-0000-0000-000000000005', '22222222-0000-0000-0000-000000000002', 'Lanzamiento',           5),
  ('33333333-0000-0000-0000-000000000006', '22222222-0000-0000-0000-000000000002', 'Medición y Reportes',   6),
  ('33333333-0000-0000-0000-000000000007', '22222222-0000-0000-0000-000000000002', 'Admon y Finanzas',      7),
  ('33333333-0000-0000-0000-000000000008', '22222222-0000-0000-0000-000000000002', 'Revisiones',            8);

-- Tareas tipo por frente (muestra en Onboarding y Levantamientos)
INSERT INTO servicio_tareas_plantilla (frente_plantilla_id, nombre, orden) VALUES
  ('33333333-0000-0000-0000-000000000001', 'Kick-off con el cliente',             1),
  ('33333333-0000-0000-0000-000000000001', 'Conexión de plataformas',             2),
  ('33333333-0000-0000-0000-000000000001', 'Diagnóstico inicial',                 3),
  ('33333333-0000-0000-0000-000000000002', 'Plan de marketing digital',           1),
  ('33333333-0000-0000-0000-000000000002', 'Definición de buyer persona',         2),
  ('33333333-0000-0000-0000-000000000003', 'Parrilla de contenidos',              1),
  ('33333333-0000-0000-0000-000000000003', 'Producción audiovisual',              2),
  ('33333333-0000-0000-0000-000000000004', 'Configuración CRM',                   1),
  ('33333333-0000-0000-0000-000000000004', 'Automatizaciones de email',           2),
  ('33333333-0000-0000-0000-000000000005', 'Lanzamiento de campaña',              1),
  ('33333333-0000-0000-0000-000000000005', 'Tableros KPI',                        2),
  ('33333333-0000-0000-0000-000000000006', 'Reporte mensual',                     1),
  ('33333333-0000-0000-0000-000000000006', 'Scorecard del período',               2),
  ('33333333-0000-0000-0000-000000000007', 'Contrato y facturación',              1),
  ('33333333-0000-0000-0000-000000000007', 'Seguimiento de pagos',                2),
  ('33333333-0000-0000-0000-000000000008', 'Revisión de estructura organizacional', 1);

-- ── 3. ETIQUETAS ─────────────────────────────────────────────
INSERT INTO etiquetas (nombre, color) VALUES
  ('Urgente',       '#C0553B'),
  ('Cliente',       '#3f9d6d'),
  ('Entregable',    '#223c36'),
  ('Revisión',      '#E0A93B');

-- ── 4. CLIENTE ───────────────────────────────────────────────
INSERT INTO clientes (id, razon_social, rfc, industria, responsable_nuwek_id) VALUES
  ('44444444-0000-0000-0000-000000000001', 'Empresa Demo S.A. de C.V.', 'EDE240501ABC', 'Tecnología',
   '11111111-0000-0000-0000-000000000002');

-- Persona cliente
INSERT INTO personas (id, tipo, nombre, email, telefono) VALUES
  ('11111111-0000-0000-0000-000000000010', 'cliente', 'Carlos Cliente', 'carlos@demo.mx', '5512345678'),
  ('11111111-0000-0000-0000-000000000011', 'cliente', 'María Contacto', 'maria@demo.mx',  '5587654321');

INSERT INTO cliente_colaboradores (cliente_id, persona_id, rol) VALUES
  ('44444444-0000-0000-0000-000000000001', '11111111-0000-0000-0000-000000000010', 'Director General'),
  ('44444444-0000-0000-0000-000000000001', '11111111-0000-0000-0000-000000000011', 'Coordinadora de Marketing');

-- ── 5. PROYECTO ──────────────────────────────────────────────
INSERT INTO proyectos (
  id, cliente_id, servicio_id, servicio_version_id,
  nombre, precio_total, pago_mensual, num_meses, dia_pago,
  alcances, fecha_inicio, fecha_cierre_planeada
) VALUES (
  '55555555-0000-0000-0000-000000000001',
  '44444444-0000-0000-0000-000000000001',
  '22222222-0000-0000-0000-000000000001',
  '22222222-0000-0000-0000-000000000002',
  'Marketing · Empresa Demo',
  162500, 27083.33, 6, 5,
  '6 meses de marketing digital: estrategia, contenidos, CRM, 2 campañas de lanzamiento, 2 reportes mensuales',
  '2024-05-01', '2024-10-31'
);

-- Pagos esperados (6 mensualidades)
INSERT INTO proyecto_pagos (proyecto_id, fecha_esperada, monto) VALUES
  ('55555555-0000-0000-0000-000000000001', '2024-05-05', 27083.33),
  ('55555555-0000-0000-0000-000000000001', '2024-06-05', 27083.33),
  ('55555555-0000-0000-0000-000000000001', '2024-07-05', 27083.33),
  ('55555555-0000-0000-0000-000000000001', '2024-08-05', 27083.33),
  ('55555555-0000-0000-0000-000000000001', '2024-09-05', 27083.33),
  ('55555555-0000-0000-0000-000000000001', '2024-10-05', 27083.35);

-- ── 6. ETAPAS ────────────────────────────────────────────────
INSERT INTO etapas (id, proyecto_id, nombre, numero, fecha_inicio, fecha_fin) VALUES
  ('66666666-0000-0000-0000-000000000001', '55555555-0000-0000-0000-000000000001', 'Etapa 1 · Arranque',     1, '2024-05-01', '2024-07-31'),
  ('66666666-0000-0000-0000-000000000002', '55555555-0000-0000-0000-000000000001', 'Etapa 2 · Operación',    2, '2024-08-01', '2024-10-31'),
  ('66666666-0000-0000-0000-000000000003', '55555555-0000-0000-0000-000000000001', 'Etapa 3 · Continuidad',  3, '2024-11-01', '2025-01-31');

-- ── 7. FRENTES Y TAREAS (generados desde plantilla) ──────────
SELECT crear_proyecto_desde_servicio('55555555-0000-0000-0000-000000000001');

-- ── 8. SUBTAREAS DE EJEMPLO ──────────────────────────────────
-- Necesitamos los IDs de las tareas generadas para insertar subtareas.
-- Usamos un bloque DO para hacerlo dinámicamente.
DO $$
DECLARE
  v_tarea_kickoff     UUID;
  v_tarea_parrilla    UUID;
  v_tarea_reporte     UUID;
BEGIN
  -- Buscar tarea "Kick-off con el cliente" del proyecto
  SELECT t.id INTO v_tarea_kickoff
  FROM tareas t
  JOIN frentes f ON f.id = t.frente_id
  WHERE f.proyecto_id = '55555555-0000-0000-0000-000000000001'
    AND t.nombre = 'Kick-off con el cliente'
  LIMIT 1;

  SELECT t.id INTO v_tarea_parrilla
  FROM tareas t
  JOIN frentes f ON f.id = t.frente_id
  WHERE f.proyecto_id = '55555555-0000-0000-0000-000000000001'
    AND t.nombre = 'Parrilla de contenidos'
  LIMIT 1;

  SELECT t.id INTO v_tarea_reporte
  FROM tareas t
  JOIN frentes f ON f.id = t.frente_id
  WHERE f.proyecto_id = '55555555-0000-0000-0000-000000000001'
    AND t.nombre = 'Reporte mensual'
  LIMIT 1;

  -- Subtarea dentro de Etapa 1 (dentro de rango)
  IF v_tarea_kickoff IS NOT NULL THEN
    INSERT INTO subtareas (tarea_id, nombre, persona_principal_id, fecha, tiempo_invertido, tarifa_historica, completado)
    VALUES (
      v_tarea_kickoff,
      'Llamada de kick-off inicial',
      '11111111-0000-0000-0000-000000000002',
      '2024-05-10',
      2.0, 900, TRUE
    );
    -- Invitar al cliente
    INSERT INTO subtarea_invitados (subtarea_id, persona_id)
    SELECT id, '11111111-0000-0000-0000-000000000010'
    FROM subtareas WHERE tarea_id = v_tarea_kickoff AND nombre = 'Llamada de kick-off inicial';
  END IF;

  -- Subtarea en Etapa 2 (dentro de rango)
  IF v_tarea_parrilla IS NOT NULL THEN
    INSERT INTO subtareas (tarea_id, nombre, persona_principal_id, fecha, tiempo_invertido, tarifa_historica, completado)
    VALUES (
      v_tarea_parrilla,
      'Entrega parrilla agosto',
      '11111111-0000-0000-0000-000000000003',
      '2024-08-15',
      3.5, 650, TRUE
    );
  END IF;

  -- Subtarea FUERA DE RANGO (ninguna etapa la contiene → desviación pendiente)
  IF v_tarea_reporte IS NOT NULL THEN
    INSERT INTO subtareas (tarea_id, nombre, persona_principal_id, fecha, completado)
    VALUES (
      v_tarea_reporte,
      'Reporte diciembre (fuera de etapa)',
      '11111111-0000-0000-0000-000000000002',
      '2024-12-10',  -- Etapa 3 cierra 31 ene 2025, pero si no existe Etapa 3 → NULL
      FALSE
    );
  END IF;

END $$;
