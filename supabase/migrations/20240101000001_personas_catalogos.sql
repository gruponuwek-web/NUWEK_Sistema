-- ============================================================
-- MIGRACIÓN 1: Personas y Catálogos (Nivel 0)
-- ============================================================

-- ── Extensiones ─────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ── PERSONAS ────────────────────────────────────────────────
-- Catálogo unificado: Nuwek, Cliente, Externo
CREATE TABLE personas (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  tipo            TEXT NOT NULL CHECK (tipo IN ('nuwek','cliente','externo')),
  rol_nuwek       TEXT CHECK (
                    (tipo = 'nuwek' AND rol_nuwek IN ('direccion','coordinacion','operativo'))
                    OR (tipo != 'nuwek' AND rol_nuwek IS NULL)
                  ),
  nombre          TEXT NOT NULL,
  email           TEXT,
  telefono        TEXT,
  tarifa_hora     NUMERIC(10,2),  -- solo para tipo='nuwek'
  activo          BOOLEAN NOT NULL DEFAULT TRUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE UNIQUE INDEX personas_user_id_unique ON personas (user_id) WHERE user_id IS NOT NULL;

-- ── TARIFAS HISTÓRICO ───────────────────────────────────────
-- Log inmutable de cambios de tarifa. Permite calcular margen
-- de proyectos pasados aunque la tarifa suba después.
CREATE TABLE tarifas_historico (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  persona_id      UUID NOT NULL REFERENCES personas(id) ON DELETE CASCADE,
  tarifa_hora     NUMERIC(10,2) NOT NULL,
  vigente_desde   DATE NOT NULL,
  vigente_hasta   DATE,  -- NULL = tarifa vigente actual
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
-- Solo puede haber una tarifa vigente (vigente_hasta IS NULL) por persona
CREATE UNIQUE INDEX tarifas_vigente_actual ON tarifas_historico (persona_id)
  WHERE vigente_hasta IS NULL;

-- ── SERVICIOS ───────────────────────────────────────────────
CREATE TABLE servicios (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nombre      TEXT NOT NULL,
  descripcion TEXT,
  activo      BOOLEAN NOT NULL DEFAULT TRUE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── VERSIONES DE SERVICIO (plantilla versionada) ────────────
CREATE TABLE servicio_versiones (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  servicio_id UUID NOT NULL REFERENCES servicios(id) ON DELETE CASCADE,
  version     INTEGER NOT NULL,
  notas       TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (servicio_id, version)
);

-- ── FRENTES PLANTILLA ───────────────────────────────────────
CREATE TABLE servicio_frentes_plantilla (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  version_id  UUID NOT NULL REFERENCES servicio_versiones(id) ON DELETE CASCADE,
  nombre      TEXT NOT NULL,
  orden       INTEGER NOT NULL DEFAULT 0,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── TAREAS PLANTILLA ────────────────────────────────────────
CREATE TABLE servicio_tareas_plantilla (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  frente_plantilla_id  UUID NOT NULL REFERENCES servicio_frentes_plantilla(id) ON DELETE CASCADE,
  nombre               TEXT NOT NULL,
  descripcion          TEXT,
  orden                INTEGER NOT NULL DEFAULT 0,
  created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── ETIQUETAS ───────────────────────────────────────────────
CREATE TABLE etiquetas (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nombre     TEXT NOT NULL,
  color      TEXT DEFAULT '#9aa39f',  -- hex
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── UPDATED_AT TRIGGER ──────────────────────────────────────
CREATE OR REPLACE FUNCTION fn_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_personas_updated_at
  BEFORE UPDATE ON personas
  FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();

CREATE TRIGGER tg_servicios_updated_at
  BEFORE UPDATE ON servicios
  FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();
