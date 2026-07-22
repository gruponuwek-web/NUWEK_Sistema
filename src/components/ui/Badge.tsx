import { type ReactNode } from 'react'

type Variant = 'default' | 'ok' | 'warn' | 'bad' | 'yellow' | 'neutral'

const styles: Record<Variant, string> = {
  default: 'bg-[#f0efe6] border-[var(--line)] text-[var(--green)]',
  ok:      'bg-[#eaf5ee] border-[#cfe8d9] text-[#2c6b4c]',
  warn:    'bg-amber-50 border-amber-200 text-amber-700',
  bad:     'bg-red-50 border-red-200 text-red-700',
  yellow:  'bg-[var(--yellow)] border-[var(--yellow)] text-[var(--green-deep)]',
  neutral: 'bg-[var(--line)] border-[var(--line)] text-[var(--muted)]',
}

export function Badge({
  children,
  variant = 'default',
  className = '',
}: {
  children: ReactNode
  variant?: Variant
  className?: string
}) {
  return (
    <span
      className={`inline-flex items-center border rounded-full px-2.5 py-0.5
                  font-[Space_Grotesk] text-xs font-semibold whitespace-nowrap
                  ${styles[variant]} ${className}`}
    >
      {children}
    </span>
  )
}
