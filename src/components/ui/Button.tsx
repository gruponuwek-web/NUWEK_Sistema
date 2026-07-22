import { type ButtonHTMLAttributes, type ReactNode } from 'react'

type Variant = 'primary' | 'secondary' | 'ghost' | 'danger'
type Size = 'sm' | 'md'

const variants: Record<Variant, string> = {
  primary:   'bg-[var(--green)] text-white hover:bg-[var(--green-deep)]',
  secondary: 'bg-[var(--yellow)] text-[var(--green-deep)] hover:brightness-95',
  ghost:     'bg-transparent text-[var(--green)] hover:bg-[var(--line)]',
  danger:    'bg-[var(--bad)] text-white hover:brightness-90',
}

const sizes: Record<Size, string> = {
  sm: 'px-3 py-1.5 text-xs rounded-lg gap-1.5',
  md: 'px-4 py-2.5 text-sm rounded-xl gap-2',
}

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant
  size?: Size
  children: ReactNode
}

export function Button({ variant = 'primary', size = 'md', className = '', children, ...rest }: ButtonProps) {
  return (
    <button
      className={`inline-flex items-center font-[Space_Grotesk] font-semibold
                  transition active:scale-95 disabled:opacity-50 disabled:cursor-not-allowed
                  ${variants[variant]} ${sizes[size]} ${className}`}
      {...rest}
    >
      {children}
    </button>
  )
}
