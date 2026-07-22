import { createClient } from '@/lib/supabase/server'
import { Card } from '@/components/ui/Card'
import { Badge } from '@/components/ui/Badge'
import Link from 'next/link'
import { Users, Briefcase, Clock, TrendingUp } from 'lucide-react'

export const metadata = { title: 'Dashboard' }

export default async function DashboardPage() {
  const supabase = await createClient()

  const [{ count: totalClientes }, { count: totalProyectos }, { data: proyectos }] =
    await Promise.all([
      supabase.from('clientes').select('*', { count: 'exact', head: true }).eq('activo', true),
      supabase.from('proyectos').select('*', { count: 'exact', head: true }).eq('estado', 'activo'),
      supabase
        .from('proyectos')
        .select('id, nombre, estado, fecha_cierre_planeada, clientes(razon_social)')
        .eq('estado', 'activo')
        .order('created_at', { ascending: false })
        .limit(5),
    ])

  return (
    <div className="p-8 max-w-5xl mx-auto animate-fade-in">
      {/* Header */}
      <div className="mb-8">
        <div className="eyebrow mb-1">Resumen del día</div>
        <h1 className="font-[Syne] font-extrabold text-[var(--green)] text-3xl">
          Dashboard <span className="text-[var(--yellow)]">╱</span>
        </h1>
      </div>

      {/* KPI cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        <Card className="p-5">
          <div className="flex items-start justify-between">
            <div>
              <p className="eyebrow mb-1">Clientes activos</p>
              <p className="font-[Syne] font-bold text-3xl text-[var(--green)]">{totalClientes ?? 0}</p>
            </div>
            <span className="p-2 bg-[var(--cream)] rounded-xl">
              <Users size={18} className="text-[var(--green)]" />
            </span>
          </div>
        </Card>
        <Card className="p-5">
          <div className="flex items-start justify-between">
            <div>
              <p className="eyebrow mb-1">Proyectos activos</p>
              <p className="font-[Syne] font-bold text-3xl text-[var(--green)]">{totalProyectos ?? 0}</p>
            </div>
            <span className="p-2 bg-[var(--cream)] rounded-xl">
              <Briefcase size={18} className="text-[var(--green)]" />
            </span>
          </div>
        </Card>
        <Card className="p-5">
          <div className="flex items-start justify-between">
            <div>
              <p className="eyebrow mb-1">Horas esta semana</p>
              <p className="font-[Syne] font-bold text-3xl text-[var(--green)]">—</p>
            </div>
            <span className="p-2 bg-[var(--cream)] rounded-xl">
              <Clock size={18} className="text-[var(--green)]" />
            </span>
          </div>
        </Card>
        <Card className="p-5">
          <div className="flex items-start justify-between">
            <div>
              <p className="eyebrow mb-1">Rentabilidad</p>
              <p className="font-[Syne] font-bold text-3xl text-[var(--green)]">—</p>
            </div>
            <span className="p-2 bg-[var(--cream)] rounded-xl">
              <TrendingUp size={18} className="text-[var(--green)]" />
            </span>
          </div>
        </Card>
      </div>

      {/* Proyectos recientes */}
      <Card className="overflow-hidden">
        <div className="p-5 border-b border-[var(--line)] flex items-center justify-between">
          <h2 className="font-[Syne] font-bold text-[var(--green)] text-lg">Proyectos activos</h2>
          <Link href="/clientes" className="text-sm text-[var(--muted)] hover:text-[var(--green)] transition font-[Space_Grotesk]">
            Ver todos →
          </Link>
        </div>
        {!proyectos?.length ? (
          <div className="p-8 text-center text-[var(--muted)] text-sm">
            Sin proyectos activos todavía.
          </div>
        ) : (
          <ul className="divide-y divide-[var(--line)]">
            {proyectos.map((p) => (
              <li key={p.id} className="flex items-center gap-4 px-5 py-3.5 hover:bg-[var(--cream)] transition">
                <div className="flex-1 min-w-0">
                  <p className="font-[Syne] font-semibold text-[var(--green)] text-sm truncate">{p.nombre}</p>
                  <p className="text-[var(--muted)] text-xs mt-0.5">
                    {(p.clientes as { razon_social: string } | null)?.razon_social}
                  </p>
                </div>
                {p.fecha_cierre_planeada && (
                  <span className="text-[var(--muted)] text-xs shrink-0">
                    Cierre {new Date(p.fecha_cierre_planeada).toLocaleDateString('es-MX', { month: 'short', year: '2-digit' })}
                  </span>
                )}
                <Badge variant="ok">activo</Badge>
              </li>
            ))}
          </ul>
        )}
      </Card>
    </div>
  )
}
