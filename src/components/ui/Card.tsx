import { type ReactNode } from 'react'

export function Card({
  children,
  className = '',
  accent,
}: {
  children: ReactNode
  className?: string
  accent?: 'ok' | 'warn' | 'bad' | 'green'
}) {
  const accentMap = {
    ok:    'border-l-4 border-l-[var(--ok)]',
    warn:  'border-l-4 border-l-[var(--warn)]',
    bad:   'border-l-4 border-l-[var(--bad)]',
    green: 'border-l-4 border-l-[var(--green)]',
  }
  return (
    <div
      className={`bg-[var(--surface)] border border-[var(--line)] rounded-2xl
                  shadow-[var(--shadow-sm)] ${accent ? accentMap[accent] : ''} ${className}`}
    >
      {children}
    </div>
  )
}
