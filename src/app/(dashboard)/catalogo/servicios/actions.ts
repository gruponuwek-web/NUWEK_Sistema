'use server'

import { revalidatePath } from 'next/cache'
import { createClient } from '@/lib/supabase/server'

export async function crearServicio(formData: FormData) {
  const supabase = await createClient()
  const nombre = (formData.get('nombre') as string | null) ?? 'Nuevo Servicio'

  const { data: svc, error: svcErr } = await supabase
    .from('servicios')
    .insert({ nombre, activo: true })
    .select('id')
    .single()

  if (svcErr || !svc) throw new Error(svcErr?.message ?? 'Error al crear servicio')

  // Crear versión 1 automáticamente
  await supabase
    .from('servicio_versiones')
    .insert({ servicio_id: svc.id, version: 1, notas: 'Versión inicial' })

  revalidatePath('/catalogo/servicios')
}

export async function agregarFrentePlantilla(versionId: string, nombre: string, orden: number) {
  const supabase = await createClient()
  const { error } = await supabase
    .from('servicio_frentes_plantilla')
    .insert({ version_id: versionId, nombre, orden })
  if (error) throw new Error(error.message)
  revalidatePath('/catalogo/servicios')
}

export async function agregarTareaPlantilla(frenteId: string, nombre: string, orden: number) {
  const supabase = await createClient()
  const { error } = await supabase
    .from('servicio_tareas_plantilla')
    .insert({ frente_plantilla_id: frenteId, nombre, orden })
  if (error) throw new Error(error.message)
  revalidatePath('/catalogo/servicios')
}
