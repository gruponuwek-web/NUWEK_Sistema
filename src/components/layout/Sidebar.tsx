'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { Users, FolderOpen, BookOpen, BarChart3, Settings, LogOut } from 'lucide-react'
import { logout } from '@/app/(auth)/login/actions'

const NAV = [
  { href: '/',                   label: 'Dashboard',  icon: BarChart3 },
  { href: '/clientes',           label: 'Clientes',   icon: Users },
  { href: '/catalogo/servicios', label: 'Catálogos',  icon: BookOpen },
]

export function Sidebar() {
  const path = usePathname()

  return (
    <aside className="w-60 shrink-0 flex flex-col bg-[var(--green-deep)] h-screen sticky top-0">
      {/* Marca */}
      <div className="px-5 py-5 flex items-center gap-3 border-b border-white/10">
        <span className="w-8 h-8 rounded-lg bg-[var(--yellow)] text-[var(--green-deep)] grid place-items-center font-[Syne] font-black text-sm">
          N
        </span>
        <span className="font-[Syne] font-extrabold text-white text-base tracking-tight leading-none">
          Nuwek <span className="text-[var(--yellow)]">╱</span> Sistema
        </span>
      </div>

      {/* Navegación */}
      <nav className="flex-1 px-3 py-4 flex flex-col gap-1 overflow-y-auto">
        {NAV.map(({ href, label, icon: Icon }) => {
          const active = href === '/' ? path === '/' : path.startsWith(href)
          return (
            <Link
              key={href}
              href={href}
              className={`flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                ${active
                  ? 'bg-[var(--yellow)] text-[var(--green-deep)] font-semibold'
                  : 'text-white/70 hover:text-white hover:bg-white/10'
                }`}
            >
              <Icon size={16} strokeWidth={2} />
              {label}
            </Link>
          )
        })}

        <div className="mt-4 pt-4 border-t border-white/10 flex flex-col gap-1">
          <Link
            href="/catalogo/personal"
            className="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm text-white/60 hover:text-white hover:bg-white/10 transition"
          >
            <Settings size={16} strokeWidth={2} />
            Personal
          </Link>
        </div>
      </nav>

      {/* Logout */}
      <div className="px-3 py-4 border-t border-white/10">
        <form action={logout}>
          <button
            type="submit"
            className="w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm text-white/60
                       hover:text-white hover:bg-white/10 transition"
          >
            <LogOut size={16} strokeWidth={2} />
            Salir
          </button>
        </form>
      </div>
    </aside>
  )
}
