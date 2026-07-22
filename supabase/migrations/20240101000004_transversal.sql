-- ============================================================
-- MIGRACIÓN 4: Transversal — Biblioteca
-- ============================================================

-- ── BIBLIOTECA DE ARCHIVOS Y LINKS ──────────────────────────
-- Archivos en Supabase Storage (bucket 'biblioteca')
-- Links externos. Ambos viven como ítems del proyecto.
CREATE TABLE biblioteca_items (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  proyecto_id   UUID NOT NULL REFERENCES proyectos(id) ON DELETE CASCADE,
  tipo          TEXT NOT NULL CHECK (tipo IN ('archivo','link')),
  nombre        TEXT NOT NULL,
  descripcion   TEXT,
  url           TEXT,           -- URL pública para links, o URL generada del Storage
  storage_path  TEXT,           -- ruta interna del bucket 'biblioteca' (solo para tipo=archivo)
  subido_por    UUID REFERENCES personas(id) ON DELETE SET NULL,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
