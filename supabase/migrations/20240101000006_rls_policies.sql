-- ============================================================
-- MIGRACIÓN 6: Row Level Security
-- ============================================================

-- Activar RLS en todas las tablas
ALTER TABLE personas               ENABLE ROW LEVEL SECURITY;
ALTER TABLE tarifas_historico      ENABLE ROW LEVEL SECURITY;
ALTER TABLE servicios              ENABLE ROW LEVEL SECURITY;
ALTER TABLE servicio_versiones     ENABLE ROW LEVEL SECURITY;
ALTER TABLE servicio_frentes_plantilla ENABLE ROW LEVEL SECURITY;
ALTER TABLE servicio_tareas_plantilla  ENABLE ROW LEVEL SECURITY;
ALTER TABLE etiquetas              ENABLE ROW LEVEL SECURITY;
ALTER TABLE clientes               ENABLE ROW LEVEL SECURITY;
ALTER TABLE cliente_colaboradores  ENABLE ROW LEVEL SECURITY;
ALTER TABLE proyectos              ENABLE ROW LEVEL SECURITY;
ALTER TABLE proyecto_pagos         ENABLE ROW LEVEL SECURITY;
ALTER TABLE etapas                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE frentes                ENABLE ROW LEVEL SECURITY;
ALTER TABLE tareas                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE tarea_etiquetas        ENABLE ROW LEVEL SECURITY;
ALTER TABLE tarea_comentarios      ENABLE ROW LEVEL SECURITY;
ALTER TABLE tarea_viaticos         ENABLE ROW LEVEL SECURITY;
ALTER TABLE subtareas              ENABLE ROW LEVEL SECURITY;
ALTER TABLE subtarea_invitados     ENABLE ROW LEVEL SECURITY;
ALTER TABLE biblioteca_items       ENABLE ROW LEVEL SECURITY;

-- ════════════════════════════════════════════════════════════
-- PERSONAS
-- ════════════════════════════════════════════════════════════
-- Nuwek: ve y edita todas
-- Cliente: solo se ve a sí mismo
-- Externo: solo se ve a sí mismo
CREATE POLICY "personas_select" ON personas FOR SELECT USING (
  auth_es_nuwek()
  OR user_id = auth.uid()
);
CREATE POLICY "personas_insert" ON personas FOR INSERT WITH CHECK (
  auth_es_nuwek()
);
CREATE POLICY "personas_update" ON personas FOR UPDATE USING (
  auth_es_nuwek()
  OR user_id = auth.uid()
);

-- ════════════════════════════════════════════════════════════
-- TARIFAS HISTÓRICO — solo Dirección/Coordinación
-- ════════════════════════════════════════════════════════════
CREATE POLICY "tarifas_select" ON tarifas_historico FOR SELECT USING (auth_es_direccion());
CREATE POLICY "tarifas_insert" ON tarifas_historico FOR INSERT WITH CHECK (auth_es_direccion());
CREATE POLICY "tarifas_update" ON tarifas_historico FOR UPDATE USING (auth_es_direccion());

-- ════════════════════════════════════════════════════════════
-- CATÁLOGOS (servicios, versiones, plantillas, etiquetas)
-- Lectura: todos los autenticados. Escritura: solo Nuwek.
-- ════════════════════════════════════════════════════════════
CREATE POLICY "servicios_select" ON servicios FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "servicios_write"  ON servicios FOR ALL    USING (auth_es_nuwek());

CREATE POLICY "sv_select" ON servicio_versiones FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "sv_write"  ON servicio_versiones FOR ALL    USING (auth_es_nuwek());

CREATE POLICY "sfp_select" ON servicio_frentes_plantilla FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "sfp_write"  ON servicio_frentes_plantilla FOR ALL    USING (auth_es_nuwek());

CREATE POLICY "stp_select" ON servicio_tareas_plantilla FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "stp_write"  ON servicio_tareas_plantilla FOR ALL    USING (auth_es_nuwek());

CREATE POLICY "etiquetas_select" ON etiquetas FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY "etiquetas_write"  ON etiquetas FOR ALL    USING (auth_es_nuwek());

-- ════════════════════════════════════════════════════════════
-- CLIENTES
-- Nuwek: todos. Cliente: su propio registro.
-- ════════════════════════════════════════════════════════════
CREATE POLICY "clientes_select" ON clientes FOR SELECT USING (
  auth_es_nuwek()
  OR id = auth_cliente_id()
);
CREATE POLICY "clientes_write" ON clientes FOR ALL USING (auth_es_nuwek());

CREATE POLICY "cc_select" ON cliente_colaboradores FOR SELECT USING (
  auth_es_nuwek()
  OR cliente_id = auth_cliente_id()
);
CREATE POLICY "cc_write" ON cliente_colaboradores FOR ALL USING (auth_es_nuwek());

-- ════════════════════════════════════════════════════════════
-- PROYECTOS
-- Nuwek: todos. Cliente: solo su proyecto.
-- ════════════════════════════════════════════════════════════
CREATE POLICY "proyectos_select" ON proyectos FOR SELECT USING (
  auth_es_nuwek()
  OR cliente_id = auth_cliente_id()
);
CREATE POLICY "proyectos_write" ON proyectos FOR ALL USING (auth_es_nuwek());

CREATE POLICY "pp_select" ON proyecto_pagos FOR SELECT USING (
  auth_es_nuwek()
  OR EXISTS (
    SELECT 1 FROM proyectos p
    WHERE p.id = proyecto_id AND p.cliente_id = auth_cliente_id()
  )
);
CREATE POLICY "pp_write" ON proyecto_pagos FOR ALL USING (auth_es_nuwek());

-- ════════════════════════════════════════════════════════════
-- ETAPAS, FRENTES
-- ════════════════════════════════════════════════════════════
CREATE POLICY "etapas_select" ON etapas FOR SELECT USING (
  auth_es_nuwek()
  OR EXISTS (SELECT 1 FROM proyectos p WHERE p.id = proyecto_id AND p.cliente_id = auth_cliente_id())
);
CREATE POLICY "etapas_write" ON etapas FOR ALL USING (auth_es_nuwek());

CREATE POLICY "frentes_select" ON frentes FOR SELECT USING (
  auth_es_nuwek()
  OR EXISTS (SELECT 1 FROM proyectos p WHERE p.id = proyecto_id AND p.cliente_id = auth_cliente_id())
);
CREATE POLICY "frentes_write" ON frentes FOR ALL USING (auth_es_nuwek());

-- ════════════════════════════════════════════════════════════
-- TAREAS
-- Nuwek: todas. Cliente: tareas donde participa en alguna subtarea.
-- ════════════════════════════════════════════════════════════
CREATE POLICY "tareas_select" ON tareas FOR SELECT USING (
  auth_es_nuwek()
  OR EXISTS (
    SELECT 1 FROM subtareas s
    WHERE s.tarea_id = id
      AND (
        s.persona_principal_id = auth_persona_id()
        OR EXISTS (SELECT 1 FROM subtarea_invitados si WHERE si.subtarea_id = s.id AND si.persona_id = auth_persona_id())
      )
  )
);
CREATE POLICY "tareas_write" ON tareas FOR ALL USING (auth_es_nuwek());

CREATE POLICY "te_select" ON tarea_etiquetas FOR SELECT USING (
  auth_es_nuwek()
  OR EXISTS (SELECT 1 FROM tareas t WHERE t.id = tarea_id AND EXISTS (
    SELECT 1 FROM subtareas s WHERE s.tarea_id = t.id AND s.persona_principal_id = auth_persona_id()
  ))
);
CREATE POLICY "te_write" ON tarea_etiquetas FOR ALL USING (auth_es_nuwek());

CREATE POLICY "tc_select" ON tarea_comentarios FOR SELECT USING (
  auth_es_nuwek()
  OR autor_id = auth_persona_id()
);
CREATE POLICY "tc_write" ON tarea_comentarios FOR ALL USING (auth_es_nuwek() OR autor_id = auth_persona_id());

-- Viáticos: solo Nuwek
CREATE POLICY "tv_select" ON tarea_viaticos FOR SELECT USING (auth_es_nuwek());
CREATE POLICY "tv_write"  ON tarea_viaticos FOR ALL    USING (auth_es_nuwek());

-- ════════════════════════════════════════════════════════════
-- SUBTAREAS
-- Nuwek: todas. Cliente/Externo: solo donde participa.
-- ════════════════════════════════════════════════════════════
CREATE POLICY "subtareas_select" ON subtareas FOR SELECT USING (
  auth_es_nuwek()
  OR persona_principal_id = auth_persona_id()
  OR EXISTS (SELECT 1 FROM subtarea_invitados si WHERE si.subtarea_id = id AND si.persona_id = auth_persona_id())
);
CREATE POLICY "subtareas_write" ON subtareas FOR ALL USING (auth_es_nuwek());

CREATE POLICY "si_select" ON subtarea_invitados FOR SELECT USING (
  auth_es_nuwek()
  OR persona_id = auth_persona_id()
  OR EXISTS (SELECT 1 FROM subtareas s WHERE s.id = subtarea_id AND s.persona_principal_id = auth_persona_id())
);
CREATE POLICY "si_write" ON subtarea_invitados FOR ALL USING (auth_es_nuwek());

-- ════════════════════════════════════════════════════════════
-- BIBLIOTECA
-- Nuwek: todos. Cliente: solo su proyecto.
-- ════════════════════════════════════════════════════════════
CREATE POLICY "bi_select" ON biblioteca_items FOR SELECT USING (
  auth_es_nuwek()
  OR EXISTS (SELECT 1 FROM proyectos p WHERE p.id = proyecto_id AND p.cliente_id = auth_cliente_id())
);
CREATE POLICY "bi_write" ON biblioteca_items FOR ALL USING (auth_es_nuwek());
