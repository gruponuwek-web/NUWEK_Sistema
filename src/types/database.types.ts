// Este archivo se genera con: npm run supabase:types
// Tipado manual base hasta conectar Supabase local.

export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type TipoPersona = 'nuwek' | 'cliente' | 'externo'
export type RolNuwek = 'direccion' | 'coordinacion' | 'operativo'
export type EstadoProyecto = 'activo' | 'pausado' | 'cerrado'
export type EstadoTarea = 'pendiente' | 'en_progreso' | 'revision' | 'completado' | 'cancelado'
export type TipoDesviacion = 'atraso' | 'reapertura_madurez'
export type ResponsableDesviacion = 'nuwek' | 'cliente' | 'externo'
export type TipoBiblioteca = 'archivo' | 'link'
export type EstadoPago = 'pagado' | 'vencido' | 'pendiente'

export interface Database {
  public: {
    Tables: {
      personas: {
        Row: {
          id: string
          user_id: string | null
          tipo: TipoPersona
          rol_nuwek: RolNuwek | null
          nombre: string
          email: string | null
          telefono: string | null
          tarifa_hora: number | null
          activo: boolean
          created_at: string
          updated_at: string
        }
        Insert: Omit<Database['public']['Tables']['personas']['Row'], 'id' | 'created_at' | 'updated_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['personas']['Insert']>
      }
      tarifas_historico: {
        Row: {
          id: string
          persona_id: string
          tarifa_hora: number
          vigente_desde: string
          vigente_hasta: string | null
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['tarifas_historico']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['tarifas_historico']['Insert']>
      }
      servicios: {
        Row: {
          id: string
          nombre: string
          descripcion: string | null
          activo: boolean
          created_at: string
          updated_at: string
        }
        Insert: Omit<Database['public']['Tables']['servicios']['Row'], 'id' | 'created_at' | 'updated_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['servicios']['Insert']>
      }
      servicio_versiones: {
        Row: {
          id: string
          servicio_id: string
          version: number
          notas: string | null
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['servicio_versiones']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['servicio_versiones']['Insert']>
      }
      servicio_frentes_plantilla: {
        Row: {
          id: string
          version_id: string
          nombre: string
          orden: number
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['servicio_frentes_plantilla']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['servicio_frentes_plantilla']['Insert']>
      }
      servicio_tareas_plantilla: {
        Row: {
          id: string
          frente_plantilla_id: string
          nombre: string
          descripcion: string | null
          orden: number
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['servicio_tareas_plantilla']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['servicio_tareas_plantilla']['Insert']>
      }
      etiquetas: {
        Row: { id: string; nombre: string; color: string; created_at: string }
        Insert: Omit<Database['public']['Tables']['etiquetas']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['etiquetas']['Insert']>
      }
      clientes: {
        Row: {
          id: string
          razon_social: string
          rfc: string | null
          industria: string | null
          ubicacion: string | null
          web: string | null
          redes: Json
          responsable_nuwek_id: string | null
          activo: boolean
          created_at: string
          updated_at: string
        }
        Insert: Omit<Database['public']['Tables']['clientes']['Row'], 'id' | 'created_at' | 'updated_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['clientes']['Insert']>
      }
      cliente_colaboradores: {
        Row: {
          id: string
          cliente_id: string
          persona_id: string
          rol: string | null
          jefe_directo_id: string | null
          cumpleanos: string | null
          activo: boolean
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['cliente_colaboradores']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['cliente_colaboradores']['Insert']>
      }
      proyectos: {
        Row: {
          id: string
          cliente_id: string
          servicio_id: string
          servicio_version_id: string
          nombre: string
          precio_total: number
          pago_mensual: number | null
          num_meses: number | null
          dia_pago: number | null
          alcances: string | null
          fecha_inicio: string
          fecha_cierre_planeada: string | null
          estado: EstadoProyecto
          created_at: string
          updated_at: string
        }
        Insert: Omit<Database['public']['Tables']['proyectos']['Row'], 'id' | 'created_at' | 'updated_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['proyectos']['Insert']>
      }
      proyecto_pagos: {
        Row: {
          id: string
          proyecto_id: string
          fecha_esperada: string
          monto: number
          fecha_pagado: string | null
          referencia: string | null
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['proyecto_pagos']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['proyecto_pagos']['Insert']>
      }
      etapas: {
        Row: {
          id: string
          proyecto_id: string
          nombre: string
          numero: number
          fecha_inicio: string
          fecha_fin: string
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['etapas']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['etapas']['Insert']>
      }
      frentes: {
        Row: {
          id: string
          proyecto_id: string
          frente_plantilla_id: string | null
          nombre: string
          orden: number
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['frentes']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['frentes']['Insert']>
      }
      tareas: {
        Row: {
          id: string
          frente_id: string
          tarea_plantilla_id: string | null
          nombre: string
          subtitulo: string | null
          descripcion: string | null
          link_trabajo: string | null
          links_entregables: Json
          responsable_id: string | null
          estado: EstadoTarea
          fecha_limite: string | null
          created_at: string
          updated_at: string
        }
        Insert: Omit<Database['public']['Tables']['tareas']['Row'], 'id' | 'created_at' | 'updated_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['tareas']['Insert']>
      }
      subtareas: {
        Row: {
          id: string
          tarea_id: string
          nombre: string
          persona_principal_id: string | null
          fecha: string
          hora_inicio: string | null
          hora_fin: string | null
          tiempo_invertido: number | null
          tarifa_historica: number | null
          completado: boolean
          etapa_id: string | null
          desviacion_tipo: TipoDesviacion | null
          desviacion_motivo: string | null
          desviacion_responsable: ResponsableDesviacion | null
          desviacion_aprobada: boolean | null
          desviacion_aprobada_por: string | null
          desviacion_aprobada_at: string | null
          created_at: string
          updated_at: string
        }
        Insert: Omit<Database['public']['Tables']['subtareas']['Row'], 'id' | 'created_at' | 'updated_at' | 'etapa_id'> & { id?: string; etapa_id?: string | null }
        Update: Partial<Database['public']['Tables']['subtareas']['Insert']>
      }
      subtarea_invitados: {
        Row: { subtarea_id: string; persona_id: string }
        Insert: Database['public']['Tables']['subtarea_invitados']['Row']
        Update: Partial<Database['public']['Tables']['subtarea_invitados']['Insert']>
      }
      tarea_comentarios: {
        Row: {
          id: string
          tarea_id: string
          autor_id: string
          cuerpo: string
          adjuntos: Json
          menciones: Json
          created_at: string
          updated_at: string
        }
        Insert: Omit<Database['public']['Tables']['tarea_comentarios']['Row'], 'id' | 'created_at' | 'updated_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['tarea_comentarios']['Insert']>
      }
      tarea_viaticos: {
        Row: {
          id: string
          tarea_id: string
          descripcion: string
          monto: number
          fecha: string
          registrado_por: string | null
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['tarea_viaticos']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['tarea_viaticos']['Insert']>
      }
      biblioteca_items: {
        Row: {
          id: string
          proyecto_id: string
          tipo: TipoBiblioteca
          nombre: string
          descripcion: string | null
          url: string | null
          storage_path: string | null
          subido_por: string | null
          created_at: string
        }
        Insert: Omit<Database['public']['Tables']['biblioteca_items']['Row'], 'id' | 'created_at'> & { id?: string }
        Update: Partial<Database['public']['Tables']['biblioteca_items']['Insert']>
      }
    }
    Views: {
      v_rentabilidad: {
        Row: {
          proyecto_id: string
          nombre: string
          cliente_id: string
          precio_total: number
          total_viaticos: number
          costo_horas: number
          margen: number
        }
      }
      v_cobranza: {
        Row: {
          id: string
          proyecto_id: string
          proyecto_nombre: string
          cliente_id: string
          fecha_esperada: string
          monto: number
          fecha_pagado: string | null
          referencia: string | null
          estado_pago: EstadoPago
        }
      }
      v_avance_etapa: {
        Row: {
          etapa_id: string
          proyecto_id: string
          etapa_nombre: string
          numero: number
          fecha_inicio: string
          fecha_fin: string
          total_subtareas: number
          completadas: number
          pct_completado: number | null
        }
      }
    }
    Functions: {
      deducir_etapa: {
        Args: { p_proyecto_id: string; p_fecha: string }
        Returns: string | null
      }
      crear_proyecto_desde_servicio: {
        Args: { p_proyecto_id: string }
        Returns: void
      }
      auth_es_nuwek: { Args: Record<string, never>; Returns: boolean }
      auth_es_direccion: { Args: Record<string, never>; Returns: boolean }
      auth_persona_id: { Args: Record<string, never>; Returns: string | null }
      auth_cliente_id: { Args: Record<string, never>; Returns: string | null }
    }
  }
}
