import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDividerComponent } from '../../../../shared/components/atoms/divider/sgfidm-divider.component';

interface ConfiguracionOpcion {
  id: string;
  titulo: string;
  descripcion: string;
  meta?: string;
  ruta?: string;
}

/**
 * CONF-01 — Configuración (hub), canon Figma 1145:86760 en modo Solo.
 *
 * Las 8 filas del prototipo Solo se amplían con CONF-07 y CONF-11. Todas tienen
 * destino implementado; "Mi perfil" (AUTH-06) ya no figura como pendiente.
 * CONF-09 queda fuera del hub: el cambio de modo no aplica en Solo.
 *
 * OTROS MODOS (ToDo): CONF-06, CONF-08 y CONF-09. EMP-01..12 ya están
 * implementados con mocks en /empleados.
 */
@Component({
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDividerComponent],
  selector: 'sgfidm-configuracion',
  styleUrl: './configuracion.component.scss',
  templateUrl: './configuracion.component.html',
})
export class ConfiguracionComponent {
  private readonly router = inject(Router);
  private readonly modo = ConfiguracionComponent.leerModo();

  readonly aviso = signal('');

  readonly opciones: ConfiguracionOpcion[] = [
    {
      id: 'CONF-02',
      titulo: 'Negocio',
      descripcion: 'Nombre, moneda, modo de operación y datos de contacto.',
      meta: `Mi negocio · ${this.modo === 'solo' ? 'Solo' : this.modo === 'empleados' ? 'Con empleados' : 'Con sucursales'}`,
      ruta: '/inicio/configurar',
    },
    {
      id: 'CONF-04',
      titulo: 'Seguridad',
      descripcion: 'Contraseñas, bloqueo y sesiones activas.',
      meta: 'Políticas predeterminadas',
      ruta: '/dashboard/configuracion/seguridad',
    },
    {
      id: 'CONF-03',
      titulo: 'Métodos de pago',
      descripcion: 'Métodos disponibles en el punto de venta.',
      meta: '3 métodos activos',
      ruta: '/dashboard/configuracion/metodos-pago',
    },
    {
      id: 'PROD-05',
      titulo: 'Categorías de productos',
      descripcion: 'Organiza tu catálogo por categorías.',
      ruta: '/productos/categorias',
    },
    {
      id: 'FIN-04',
      titulo: 'Categorías financieras',
      descripcion: 'Agrupa tus ingresos y gastos.',
      ruta: '/finanzas/categorias',
    },
    {
      id: 'NOT-03',
      titulo: 'Preferencias de notificaciones',
      descripcion: 'Configura qué alertas recibes y cuándo.',
      ruta: '/dashboard/configuracion/notificaciones',
    },
    {
      id: 'AUTH-06',
      titulo: 'Mi perfil',
      descripcion: 'Tu cuenta, correo y teléfono vinculado.',
      meta: 'AUTH-06 · Implementado',
      ruta: '/dashboard/configuracion/mi-perfil',
    },
    {
      id: 'CONF-05',
      titulo: 'Auditoría',
      descripcion: 'Historial de operaciones sensibles.',
      meta: 'Permiso: audit.view',
      ruta: '/dashboard/configuracion/auditoria',
    },
    {
      id: 'CONF-07',
      titulo: 'Sesiones activas',
      descripcion: 'Terminales con sesión vigente.',
      ruta: '/dashboard/configuracion/sesiones',
    },
    {
      id: 'CONF-11',
      titulo: 'Comprobantes e impresión',
      descripcion: 'Papel, formato e impresión automática.',
      ruta: '/dashboard/configuracion/comprobantes',
    },
  ];

  private static leerModo(): string {
    try {
      return JSON.parse(localStorage.getItem('sgfidm-negocio') || '{}').modo || 'solo';
    } catch {
      return 'solo';
    }
  }

  abrir(opcion: ConfiguracionOpcion): void {
    if (opcion.ruta) {
      this.aviso.set('');
      this.router.navigateByUrl(opcion.ruta);
      return;
    }
    this.aviso.set(`ToDo ${opcion.id}: «${opcion.titulo}» pendiente de implementar.`);
  }
}
