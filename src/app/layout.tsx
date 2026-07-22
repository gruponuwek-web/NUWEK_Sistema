import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: { default: 'Nuwek', template: '%s · Nuwek' },
  description: 'Sistema de gestión de proyectos · Grupo Nuwek',
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="es" className="h-full">
      <body className="min-h-full flex flex-col bg-[var(--cream)] text-[var(--ink)]">
        {children}
      </body>
    </html>
  )
}
