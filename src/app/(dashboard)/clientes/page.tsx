import { createClient } from '@/lib/supabase/server'
import { Card } from '@/components/ui/Card'
import { Badge } from '@/components/ui/Badge'
import { Plus, ChevronRight } from 'lucide-react'
import Link from 'next/link'

export const metadata = { title: 'Clientes' }

export default async function ClientesPage() {
  const supabase = await createClient()

  const { data: clientes } = await supabase
    .from('clientes')
    .select(`
      *,
      responsable:personas!responsable_nuwek_id ( nombre ),
      proyectos ( id, nombre, estado )
    `)
    .eq('activo', true)
    .order('razon_social')

  return (
    <div className="p-8 max-w-5xl mx-auto animate-fade-in">
      <div className="flex items-baseline justify-between mb-6">
        <div>
          <div className="eyebrow mb-1">Nivel 1</div>
          <h1 className="font-[Syne] font-extrabold text-[var(--green)] text-3xl">
            Clientes <span className="text-[var(--yellow)]">╱</span>
          </h1>
          <p className="text-[var(--muted)] text-sm mt-1">
            Cada cliente puede tener varios proyectos activos al mismo tiempo.
          </p>
        </div>
        <button
          className="flex items-center gap-2 bg-[var(--green)] text-white
                     font-[Space_Grotesk] font-semibold text-sm px-4 py-2.5
                     rounded-xl hover:bg-[var(--green-deep)] transition"
        >
          <Plus size={15} />
          Nuevo cliente
        </button>
      </div>

      <div className="flex flex-col gap-4">
        {!clientes?.length && (
          <Card className="p-10 text-center text-[var(--muted)] text-sm">
            Sin clientes registrados todavía.
          </Card>
        )}
        {clientes?.map((c) => {
          const activos = c.proyectos?.filter((p) => p.estado === 'activo') ?? []
          return (
            <Link key={c.id} href={`/clientes/${c.id}`} className="block group">
              <Card className="p-5 hover:shadow-[var(--shadow-md)] transition-shadow cursor-pointer">
                <div className="flex items-start gap-4">
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center gap-3 mb-1">
                      <h2 className="font-[Syne] font-bold text-[var(--green)] text-lg truncate">
                        {c.razon_social}
                      </h2>
                      {activos.length > 0 && (
                        <Badge variant="ok">{activos.length} proyecto{activos.length > 1 ? 's' : ''} activo{activos.length > 1 ? 's' : ''}</Badge>
                      )}
                    </div>
                    <div className="flex flex-wrap gap-x-4 gap-y-1 text-xs text-[var(--muted)]">
                      {c.industria && <span>{c.industria}</span>}
                      {c.rfc && <span>RFC: {c.rfc}</span>}
                      {(c.responsable as { nombre: string } | null) && (
                        <span>Responsable: {(c.responsable as { nombre: string }).nombre}</span>
                      )}
                    </div>

                    {/* Proyectos resumidos */}
                    {c.proyectos && c.proyectos.length > 0 && (
                      <div className="mt-3 flex flex-wrap gap-2">
                        {c.proyectos.map((p) => (
                          <span
                            key={p.id}
                            className="bg-[var(--cream)] border border-[var(--line)] rounded-full
                                       px-3 py-1 text-xs text-[var(--green)] font-[Space_Grotesk]"
                          >
                            {p.nombre}
                          </span>
                        ))}
                      </div>
                    )}
                  </div>
                  <ChevronRight
                    size={18}
                    className="text-[var(--muted)] group-hover:text-[var(--green)] transition mt-1 shrink-0"
                  />
                </div>
              </Card>
            </Link>
          )
        })}
      </div>
    </div>
  )
}
