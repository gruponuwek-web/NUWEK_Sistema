import { createClient } from '@/lib/supabase/server'
import { Card } from '@/components/ui/Card'
import { Badge } from '@/components/ui/Badge'
import { Plus, ChevronRight } from 'lucide-react'
import Link from 'next/link'
import { crearServicio } from './actions'

export const metadata = { title: 'Catálogo de Servicios' }

export default async function ServiciosPage() {
  const supabase = await createClient()

  const { data: servicios } = await supabase
    .from('servicios')
    .select(`
      *,
      servicio_versiones (
        id, version, created_at,
        servicio_frentes_plantilla ( id, nombre, orden,
          servicio_tareas_plantilla ( id, nombre )
        )
      )
    `)
    .order('nombre')

  return (
    <div className="p-8 max-w-4xl mx-auto animate-fade-in">
      <div className="flex items-baseline justify-between mb-6">
        <div>
          <div className="eyebrow mb-1">Nivel 0 · Catálogos</div>
          <h1 className="font-[Syne] font-extrabold text-[var(--green)] text-3xl">
            Servicios <span className="text-[var(--yellow)]">╱</span>
          </h1>
          <p className="text-[var(--muted)] text-sm mt-1 max-w-lg">
            Cada servicio es una plantilla versionada de frentes y tareas tipo.
            Al crear un proyecto desde aquí, el Gantt se genera solo.
          </p>
        </div>
        <form action={crearServicio}>
          <button
            className="flex items-center gap-2 bg-[var(--green)] text-white
                       font-[Space_Grotesk] font-semibold text-sm px-4 py-2.5
                       rounded-xl hover:bg-[var(--green-deep)] transition"
          >
            <Plus size={15} />
            Nuevo servicio
          </button>
        </form>
      </div>

      <div className="flex flex-col gap-4">
        {!servicios?.length && (
          <Card className="p-10 text-center text-[var(--muted)] text-sm">
            Sin servicios registrados. Crea el primero.
          </Card>
        )}
        {servicios?.map((svc) => {
          const ultimaVersion = svc.servicio_versiones?.slice(-1)[0]
          const frentes = ultimaVersion?.servicio_frentes_plantilla ?? []
          const totalTareas = frentes.reduce(
            (acc, f) => acc + (f.servicio_tareas_plantilla?.length ?? 0), 0
          )
          return (
            <Card key={svc.id} className="overflow-hidden">
              <div className="flex items-center gap-4 p-5">
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-3 mb-1">
                    <h2 className="font-[Syne] font-bold text-[var(--green)] text-lg">{svc.nombre}</h2>
                    {ultimaVersion && (
                      <Badge variant="yellow">v{ultimaVersion.version}</Badge>
                    )}
                    {!svc.activo && <Badge variant="neutral">inactivo</Badge>}
                  </div>
                  {svc.descripcion && (
                    <p className="text-[var(--muted)] text-sm">{svc.descripcion}</p>
                  )}
                  <div className="flex gap-4 mt-2 text-xs text-[var(--muted)] font-[Space_Grotesk]">
                    <span>{frentes.length} frentes</span>
                    <span>{totalTareas} tareas tipo</span>
                  </div>
                </div>
                <Link
                  href={`/catalogo/servicios/${svc.id}`}
                  className="p-2 rounded-lg hover:bg-[var(--cream)] text-[var(--muted)] hover:text-[var(--green)] transition"
                >
                  <ChevronRight size={18} />
                </Link>
              </div>

              {/* Frentes de la versión actual */}
              {frentes.length > 0 && (
                <div className="border-t border-[var(--line)] px-5 py-3 flex flex-wrap gap-2">
                  {frentes
                    .sort((a, b) => a.orden - b.orden)
                    .map((f) => (
                      <span
                        key={f.id}
                        className="bg-[var(--cream)] border border-[var(--line)] rounded-full
                                   px-3 py-1 text-xs text-[var(--green)] font-[Space_Grotesk] font-medium"
                      >
                        {f.nombre}
                      </span>
                    ))}
                </div>
              )}
            </Card>
          )
        })}
      </div>
    </div>
  )
}
