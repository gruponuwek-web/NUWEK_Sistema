-- ============================================================
-- MIGRACIÓN 3: Gantt — Etapas (N3), Frentes (N4),
--              Tareas (N5), Subtareas (N6)
-- ============================================================

-- ── ETAPAS (columnas del Gantt) ─────────────────────────────
CREATE TABLE etapas (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  proyecto_id  UUID NOT NULL REFERENCES proyectos(id) ON DELETE CASCADE,
  nombre       TEXT NOT NULL,
  numero       INTEGER NOT NULL,
  fecha_inicio DATE NOT NULL,
  fecha_fin    DATE NOT NULL,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (proyecto_id, numero),
  CHECK (fecha_fin > fecha_inicio)
);

-- ── FRENTES (filas del Gantt) ───────────────────────────────
CREATE TABLE frentes (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  proyecto_id          UUID NOT NULL REFERENCES proyectos(id) ON DELETE CASCADE,
  frente_plantilla_id  UUID REFERENCES servicio_frentes_plantilla(id) ON DELETE SET NULL,
  nombre               TEXT NOT NULL,
  orden                INTEGER NOT NULL DEFAULT 0,
  created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── TAREAS ──────────────────────────────────────────────────
CREATE TABLE tareas (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  frente_id           UUID NOT NULL REFERENCES frentes(id) ON DELETE CASCADE,
  tarea_plantilla_id  UUID REFERENCES servicio_tareas_plantilla(id) ON DELETE SET NULL,
  nombre              TEXT NOT NULL,
  subtitulo           TEXT,
  descripcion         TEXT,
  link_trabajo        TEXT,
  links_entregables   JSONB NOT NULL DEFAULT '[]',  -- [{label, url}]
  responsable_id      UUID REFERENCES personas(id) ON DELETE SET NULL,
  estado              TEXT NOT NULL DEFAULT 'pendiente'
                      CHECK (estado IN ('pendiente','en_progreso','revision','completado','cancelado')),
  fecha_limite        DATE,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE tarea_etiquetas (
  tarea_id    UUID NOT NULL REFERENCES tareas(id) ON DELETE CASCADE,
  etiqueta_id UUID NOT NULL REFERENCES etiquetas(id) ON DELETE CASCADE,
  PRIMARY KEY (tarea_id, etiqueta_id)
);

CREATE TABLE tarea_comentarios (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tarea_id    UUID NOT NULL REFERENCES tareas(id) ON DELETE CASCADE,
  autor_id    UUID NOT NULL REFERENCES personas(id) ON DELETE CASCADE,
  cuerpo      TEXT NOT NULL,
  adjuntos    JSONB NOT NULL DEFAULT '[]',  -- [{nombre, url, storage_path}]
  menciones   JSONB NOT NULL DEFAULT '[]',  -- [persona_id]
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE tarea_viaticos (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tarea_id         UUID NOT NULL REFERENCES tareas(id) ON DELETE CASCADE,
  descripcion      TEXT NOT NULL,
  monto            NUMERIC(10,2) NOT NULL,
  fecha            DATE NOT NULL,
  registrado_por   UUID REFERENCES personas(id) ON DELETE SET NULL,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── SUBTAREAS ───────────────────────────────────────────────
CREATE TABLE subtareas (
  id                         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tarea_id                   UUID NOT NULL REFERENCES tareas(id) ON DELETE CASCADE,
  nombre                     TEXT NOT NULL,
  persona_principal_id       UUID REFERENCES personas(id) ON DELETE SET NULL,
  fecha                      DATE NOT NULL,
  hora_inicio                TIME,
  hora_fin                   TIME,
  tiempo_invertido           NUMERIC(5,2),   -- horas decimales (1.5 = 1h30m)
  tarifa_historica           NUMERIC(10,2),  -- snapshot al registrar tiempo
  completado                 BOOLEAN NOT NULL DEFAULT FALSE,

  -- Etapa deducida automáticamente via trigger (puede ser NULL = fuera de rango)
  etapa_id                   UUID REFERENCES etapas(id) ON DELETE SET NULL,

  -- Desviación: clasificada cuando etapa_id IS NULL o cuando el equipo la marca
  desviacion_tipo            TEXT CHECK (desviacion_tipo IN ('atraso','reapertura_madurez')),
  desviacion_motivo          TEXT,
  desviacion_responsable     TEXT CHECK (desviacion_responsable IN ('nuwek','cliente','externo')),
  desviacion_aprobada        BOOLEAN,        -- solo para reapertura_madurez
  desviacion_aprobada_por    UUID REFERENCES personas(id) ON DELETE SET NULL,
  desviacion_aprobada_at     TIMESTAMPTZ,

  created_at                 TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at                 TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE subtarea_invitados (
  subtarea_id  UUID NOT NULL REFERENCES subtareas(id) ON DELETE CASCADE,
  persona_id   UUID NOT NULL REFERENCES personas(id) ON DELETE CASCADE,
  PRIMARY KEY (subtarea_id, persona_id)
);

-- ── TRIGGERS ────────────────────────────────────────────────
CREATE TRIGGER tg_tareas_updated_at
  BEFORE UPDATE ON tareas
  FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();

CREATE TRIGGER tg_subtareas_updated_at
  BEFORE UPDATE ON subtareas
  FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();

CREATE TRIGGER tg_comentarios_updated_at
  BEFORE UPDATE ON tarea_comentarios
  FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();
