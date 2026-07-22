import { createClient } from '@/lib/supabase/server'
import { Card } from '@/components/ui/Card'
import { Badge } from '@/components/ui/Badge'
import { UserPlus } from 'lucide-react'
import type { RolNuwek } from '@/types/database.types'

export const metadata = { title: 'Personal Nuwek' }

const ROL_LABEL: Record<RolNuwek, string> = {
  direccion:    'Dirección',
  coordinacion: 'Coordinación',
  operativo:    'Operativo',
}

export default async function PersonalPage() {
  const supabase = await createClient()

  const { data: personal } = await supabase
    .from('personas')
    .select('*')
    .eq('tipo', 'nuwek')
    .eq('activo', true)
    .order('nombre')

  return (
    <div className="p-8 max-w-4xl mx-auto animate-fade-in">
      <div className="flex items-baseline justify-between mb-6">
        <div>
          <div className="eyebrow mb-1">Nivel 0 · Catálogos</div>
          <h1 className="font-[Syne] font-extrabold text-[var(--green)] text-3xl">
            Personal <span className="text-[var(--yellow)]">╱</span>
          </h1>
          <p className="text-[var(--muted)] text-sm mt-1">
            Equipo Nuwek. Las tarifas son visibles solo para Dirección y Coordinación.
          </p>
        </div>
        <button
          className="flex items-center gap-2 bg-[var(--green)] text-white
                     font-[Space_Grotesk] font-semibold text-sm px-4 py-2.5
                     rounded-xl hover:bg-[var(--green-deep)] transition"
        >
          <UserPlus size={15} />
          Agregar persona
        </button>
      </div>

      <Card className="overflow-hidden">
        {!personal?.length ? (
          <div className="p-10 text-center text-[var(--muted)] text-sm">
            Sin personal registrado.
          </div>
        ) : (
          <table className="w-full">
            <thead>
              <tr className="border-b border-[var(--line)] bg-[var(--cream)]">
                <th className="text-left px-5 py-3 eyebrow text-[10px]">Nombre</th>
                <th className="text-left px-4 py-3 eyebrow text-[10px]">Rol</th>
                <th className="text-left px-4 py-3 eyebrow text-[10px]">Correo</th>
                <th className="text-right px-5 py-3 eyebrow text-[10px]">Tarifa / hr</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[var(--line)]">
              {personal.map((p) => (
                <tr key={p.id} className="hover:bg-[var(--cream)] transition">
                  <td className="px-5 py-3.5 font-[Syne] font-semibold text-[var(--green)] text-sm">
                    {p.nombre}
                  </td>
                  <td className="px-4 py-3.5">
                    {p.rol_nuwek && (
                      <Badge variant={p.rol_nuwek === 'direccion' ? 'yellow' : 'default'}>
                        {ROL_LABEL[p.rol_nuwek]}
                      </Badge>
                    )}
                  </td>
                  <td className="px-4 py-3.5 text-[var(--muted)] text-sm">{p.email ?? '—'}</td>
                  <td className="px-5 py-3.5 text-right font-[Space_Grotesk] text-sm text-[var(--green)] font-semibold">
                    {p.tarifa_hora != null ? `$${p.tarifa_hora.toLocaleString('es-MX')}/hr` : '—'}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </Card>
    </div>
  )
}
