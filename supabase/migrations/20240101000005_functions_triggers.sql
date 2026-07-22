-- ============================================================
-- MIGRACIÓN 5: Funciones de negocio y triggers
-- ============================================================

-- ── HELPERS DE ROL (usados en RLS) ──────────────────────────

CREATE OR REPLACE FUNCTION auth_persona()
RETURNS personas AS $$
  SELECT * FROM personas WHERE user_id = auth.uid() LIMIT 1;
$$ LANGUAGE sql STABLE SECURITY DEFINER;

CREATE OR REPLACE FUNCTION auth_es_nuwek() RETURNS BOOLEAN AS $$
  SELECT tipo = 'nuwek' FROM personas WHERE user_id = auth.uid() LIMIT 1;
$$ LANGUAGE sql STABLE SECURITY DEFINER;

CREATE OR REPLACE FUNCTION auth_es_direccion() RETURNS BOOLEAN AS $$
  SELECT tipo = 'nuwek' AND rol_nuwek IN ('direccion','coordinacion')
  FROM personas WHERE user_id = auth.uid() LIMIT 1;
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- Devuelve el cliente_id del usuario logueado (si es tipo=cliente)
CREATE OR REPLACE FUNCTION auth_cliente_id() RETURNS UUID AS $$
  SELECT cc.cliente_id
  FROM cliente_colaboradores cc
  JOIN personas p ON p.id = cc.persona_id
  WHERE p.user_id = auth.uid()
    AND p.tipo = 'cliente'
    AND cc.activo = TRUE
  LIMIT 1;
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- Devuelve el persona_id del usuario logueado
CREATE OR REPLACE FUNCTION auth_persona_id() RETURNS UUID AS $$
  SELECT id FROM personas WHERE user_id = auth.uid() LIMIT 1;
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- ── DEDUCCIÓN DE ETAPA ───────────────────────────────────────
-- Regla central: la fecha de la subtarea determina su etapa.
-- Devuelve NULL si ninguna etapa la contiene ("fuera de rango").
CREATE OR REPLACE FUNCTION deducir_etapa(
  p_proyecto_id  UUID,
  p_fecha        DATE
) RETURNS UUID AS $$
DECLARE
  v_etapa_id UUID;
BEGIN
  SELECT id INTO v_etapa_id
  FROM etapas
  WHERE proyecto_id = p_proyecto_id
    AND p_fecha BETWEEN fecha_inicio AND fecha_fin
  ORDER BY numero ASC
  LIMIT 1;
  RETURN v_etapa_id;
END;
$$ LANGUAGE plpgsql STABLE;

-- ── TRIGGER: AUTO-ASIGNAR ETAPA EN SUBTAREAS ─────────────────
-- Se dispara en INSERT y en UPDATE de 'fecha' o 'tarea_id'.
CREATE OR REPLACE FUNCTION fn_subtarea_asignar_etapa()
RETURNS TRIGGER AS $$
DECLARE
  v_proyecto_id UUID;
BEGIN
  -- Obtener proyecto_id: subtarea → tarea → frente → proyecto
  SELECT f.proyecto_id INTO v_proyecto_id
  FROM frentes f
  JOIN tareas t ON t.frente_id = f.id
  WHERE t.id = NEW.tarea_id;

  NEW.etapa_id := deducir_etapa(v_proyecto_id, NEW.fecha);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_subtarea_asignar_etapa
  BEFORE INSERT OR UPDATE OF fecha, tarea_id ON subtareas
  FOR EACH ROW EXECUTE FUNCTION fn_subtarea_asignar_etapa();

-- ── TRIGGER: SNAPSHOT DE TARIFA AL REGISTRAR TIEMPO ──────────
-- Cuando se registra tiempo_invertido, guarda la tarifa histórica
-- de la persona en ese momento (para que el margen no cambie si
-- la tarifa sube después).
CREATE OR REPLACE FUNCTION fn_subtarea_snapshot_tarifa()
RETURNS TRIGGER AS $$
DECLARE
  v_tarifa NUMERIC(10,2);
BEGIN
  -- Solo actúa cuando se registra tiempo por primera vez
  IF NEW.tiempo_invertido IS NOT NULL AND OLD.tiempo_invertido IS NULL THEN
    SELECT tarifa_hora INTO v_tarifa
    FROM tarifas_historico
    WHERE persona_id = NEW.persona_principal_id
      AND vigente_desde <= NEW.fecha
      AND (vigente_hasta IS NULL OR vigente_hasta >= NEW.fecha)
    ORDER BY vigente_desde DESC
    LIMIT 1;

    -- Fallback: tarifa actual de la persona
    IF v_tarifa IS NULL THEN
      SELECT tarifa_hora INTO v_tarifa
      FROM personas WHERE id = NEW.persona_principal_id;
    END IF;

    NEW.tarifa_historica := v_tarifa;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_subtarea_snapshot_tarifa
  BEFORE UPDATE OF tiempo_invertido ON subtareas
  FOR EACH ROW EXECUTE FUNCTION fn_subtarea_snapshot_tarifa();

-- ── FUNCIÓN: CREAR PROYECTO DESDE SERVICIO ───────────────────
-- Genera automáticamente frentes y tareas desde la plantilla del
-- servicio. Se llama desde la Server Action al crear un proyecto.
CREATE OR REPLACE FUNCTION crear_proyecto_desde_servicio(
  p_proyecto_id UUID
) RETURNS VOID AS $$
DECLARE
  v_version_id   UUID;
  v_frente_pl    RECORD;
  v_tarea_pl     RECORD;
  v_frente_id    UUID;
BEGIN
  SELECT servicio_version_id INTO v_version_id
  FROM proyectos WHERE id = p_proyecto_id;

  FOR v_frente_pl IN
    SELECT * FROM servicio_frentes_plantilla
    WHERE version_id = v_version_id
    ORDER BY orden
  LOOP
    INSERT INTO frentes (proyecto_id, frente_plantilla_id, nombre, orden)
    VALUES (p_proyecto_id, v_frente_pl.id, v_frente_pl.nombre, v_frente_pl.orden)
    RETURNING id INTO v_frente_id;

    FOR v_tarea_pl IN
      SELECT * FROM servicio_tareas_plantilla
      WHERE frente_plantilla_id = v_frente_pl.id
      ORDER BY orden
    LOOP
      INSERT INTO tareas (frente_id, tarea_plantilla_id, nombre, descripcion, estado)
      VALUES (v_frente_id, v_tarea_pl.id, v_tarea_pl.nombre, v_tarea_pl.descripcion, 'pendiente');
    END LOOP;
  END LOOP;
END;
$$ LANGUAGE plpgsql;
