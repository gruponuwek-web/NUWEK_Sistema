import { login } from './actions'

export const metadata = { title: 'Ingresar' }

export default function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ error?: string; message?: string }>
}) {
  return (
    <div className="min-h-screen flex items-center justify-center bg-[var(--green-deep)] px-4">
      <div className="w-full max-w-sm">
        {/* Marca */}
        <div className="flex items-center gap-3 mb-8 justify-center">
          <span className="w-10 h-10 rounded-xl bg-[var(--yellow)] text-[var(--green-deep)] grid place-items-center font-[Syne] font-black text-lg">
            N
          </span>
          <span className="font-[Syne] font-extrabold text-white text-xl tracking-tight">
            Nuwek <span className="text-[var(--yellow)]">╱</span> Sistema
          </span>
        </div>

        <div className="bg-white rounded-2xl shadow-xl p-8">
          <h1 className="font-[Syne] font-bold text-[var(--green)] text-2xl mb-1">Bienvenido</h1>
          <p className="text-[var(--muted)] text-sm mb-6">Ingresa con tu correo y contraseña.</p>

          <form action={login} className="flex flex-col gap-4">
            <div className="flex flex-col gap-1">
              <label htmlFor="email" className="eyebrow text-xs">Correo</label>
              <input
                id="email" name="email" type="email" required autoComplete="email"
                className="border border-[var(--line)] rounded-lg px-3 py-2.5 text-sm
                           focus:outline-none focus:border-[var(--green)] focus:ring-2
                           focus:ring-[var(--green)]/20 transition"
                placeholder="tu@correo.mx"
              />
            </div>
            <div className="flex flex-col gap-1">
              <label htmlFor="password" className="eyebrow text-xs">Contraseña</label>
              <input
                id="password" name="password" type="password" required autoComplete="current-password"
                className="border border-[var(--line)] rounded-lg px-3 py-2.5 text-sm
                           focus:outline-none focus:border-[var(--green)] focus:ring-2
                           focus:ring-[var(--green)]/20 transition"
                placeholder="••••••••"
              />
            </div>

            <button
              type="submit"
              className="mt-2 bg-[var(--green)] text-white font-[Space_Grotesk] font-semibold
                         py-2.5 rounded-lg hover:bg-[var(--green-deep)] transition text-sm"
            >
              Ingresar
            </button>
          </form>
        </div>

        <p className="text-center text-[var(--neutral)] text-xs mt-6">
          Grupo Nuwek · Acceso interno
        </p>
      </div>
    </div>
  )
}
