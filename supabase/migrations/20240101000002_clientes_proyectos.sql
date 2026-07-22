-- ============================================================
-- MIGRACIÓN 2: Clientes (N1) y Proyectos (N2)
-- ============================================================

-- ── CLIENTES ────────────────────────────────────────────────
CREATE TABLE clientes (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  razon_social          TEXT NOT NULL,
  rfc                   TEXT,
  industria             TEXT,
  ubicacion             TEXT,
  web                   TEXT,
  redes                 JSONB DEFAULT '{}',  -- {instagram, facebook, linkedin, twitter}
  responsable_nuwek_id  UUID REFERENCES personas(id) ON DELETE SET NULL,
  activo                BOOLEAN NOT NULL DEFAULT TRUE,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── COLABORADORES DEL CLIENTE ───────────────────────────────
-- Vincula personas (tipo=cliente) con su empresa
CREATE TABLE cliente_colaboradores (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cliente_id       UUID NOT NULL REFERENCES clientes(id) ON DELETE CASCADE,
  persona_id       UUID NOT NULL REFERENCES personas(id) ON DELETE CASCADE,
  rol              TEXT,
  jefe_directo_id  UUID REFERENCES personas(id) ON DELETE SET NULL,
  cumpleanos       DATE,
  activo           BOOLEAN NOT NULL DEFAULT TRUE,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (cliente_id, persona_id)
);

-- ── PROYECTOS ───────────────────────────────────────────────
-- Un proyecto = un servicio comprado. Tiene su propio Gantt y facturación.
CREATE TABLE proyectos (
  id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cliente_id              UUID NOT NULL REFERENCES clientes(id) ON DELETE RESTRICT,
  servicio_id             UUID NOT NULL REFERENCES servicios(id) ON DELETE RESTRICT,
  servicio_version_id     UUID NOT NULL REFERENCES servicio_versiones(id) ON DELETE RESTRICT,
  nombre                  TEXT NOT NULL,
  precio_total            NUMERIC(12,2) NOT NULL,
  pago_mensual            NUMERIC(12,2),
  num_meses               INTEGER,
  dia_pago                INTEGER CHECK (dia_pago BETWEEN 1 AND 31),
  alcances                TEXT,  -- TODO fase 2: estructurar como jsonb [{descripcion, cantidad, usado}]
  fecha_inicio            DATE NOT NULL,
  fecha_cierre_planeada   DATE,
  estado                  TEXT NOT NULL DEFAULT 'activo'
                          CHECK (estado IN ('activo','pausado','cerrado')),
  created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── PAGOS DEL PROYECTO (cobranza) ───────────────────────────
CREATE TABLE proyecto_pagos (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  proyecto_id     UUID NOT NULL REFERENCES proyectos(id) ON DELETE CASCADE,
  fecha_esperada  DATE NOT NULL,
  monto           NUMERIC(12,2) NOT NULL,
  fecha_pagado    DATE,
  referencia      TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── TRIGGERS ────────────────────────────────────────────────
CREATE TRIGGER tg_clientes_updated_at
  BEFORE UPDATE ON clientes
  FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();

CREATE TRIGGER tg_proyectos_updated_at
  BEFORE UPDATE ON proyectos
  FOR EACH ROW EXECUTE FUNCTION fn_set_updated_at();
