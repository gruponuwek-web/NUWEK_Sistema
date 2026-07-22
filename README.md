# Sistema Nuwek

Plataforma interna de gestión de proyectos para Grupo Nuwek.
Stack: **Next.js 16 · Supabase (PostgreSQL) · TypeScript · Tailwind CSS v4**

---

## Arranque rápido

### 1. Pre-requisitos
- Node.js ≥ 18
- Docker Desktop (para Supabase local)
- Supabase CLI incluido como devDependency: `npx supabase`

### 2. Variables de entorno

```bash
cp .env.local.example .env.local
# Edita .env.local con las claves que Supabase CLI imprime en el paso 3
```

### 3. Supabase local

```bash
# Iniciar contenedores (Docker debe estar corriendo)
npx supabase start

# Aplicar migraciones + seed
npx supabase db reset

# Generar tipos TypeScript desde el esquema
npm run supabase:types
```

`supabase start` imprime las claves — cópialas a `.env.local`:
```
API URL:  http://127.0.0.1:54321
anon key: eyJ...
service_role key: eyJ...
```

### 4. Servidor de desarrollo

```bash
npm run dev   # → http://localhost:3000
```

### 5. Tests de reglas de negocio

```bash
npm test
```

---

## Estructura de la base de datos

```
Nivel 0 · Catálogos
  personas · tarifas_historico · servicios · servicio_versiones
  servicio_frentes_plantilla · servicio_tareas_plantilla · etiquetas

Nivel 1 · Cliente
  clientes · cliente_colaboradores

Nivel 2 · Proyecto
  proyectos · proyecto_pagos

Nivel 3 · Etapas (columnas del Gantt)
  etapas

Nivel 4 · Frentes (filas del Gantt)
  frentes

Nivel 5 · Tareas
  tareas · tarea_etiquetas · tarea_comentarios · tarea_viaticos

Nivel 6 · Subtareas
  subtareas · subtarea_invitados

Transversal
  biblioteca_items
```

## Reglas de negocio clave

**Deducción de etapa** — la fecha de cada subtarea determina su etapa vía trigger SQL.
Si ninguna etapa la contiene, `etapa_id` queda `NULL` y queda pendiente de clasificación.

**Desviaciones** — dos tipos que no se confunden:
- `atraso`: requiere motivo y responsable, afecta métricas
- `reapertura_madurez`: requiere aprobación de Dirección, no afecta KPIs

**Rentabilidad** — `Margen = Precio − (Viáticos + Σ(horas × tarifa_historica))`.
La `tarifa_historica` se captura al registrar tiempo; no cambia si la tarifa sube después.

**Plantillas versionadas** — al crear un proyecto, `crear_proyecto_desde_servicio()` genera
frentes y tareas base desde la versión de plantilla registrada.

## Roles y RLS

| Rol | Acceso |
|---|---|
| Dirección / Coordinación | Total, incluye tarifas y rentabilidad |
| Operativo (Nuwek) | Sus proyectos, sin tarifas ni márgenes |
| Cliente | Sus subtareas y biblioteca del proyecto |
| Externo | Solo lo que se le invita |

RLS activado en todas las tablas. Las políticas corren en la base, no solo en la UI.

## Fases de construcción

- [x] **Fase 1** — Fundaciones: esquema completo, RLS, auth, catálogos (Nivel 0)
- [ ] **Fase 2** — Núcleo operativo: Cliente / Proyecto / Gantt / Tareas / Subtareas
- [ ] **Fase 3** — Gantt visual + desviaciones
- [ ] **Fase 4** — KPIs gerenciales y portal de rentabilidad
