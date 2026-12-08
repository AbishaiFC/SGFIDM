import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDividerComponent } from '../../../../shared/components/atoms/divider/sgfidm-divider.component';
import { SgfidmIconComponent } from '../../../../shared/components/atoms/icon/sgfidm-icon.component';

interface ConfiguracionOpcion {
  id: string;
  title: string;
  description: string;
  meta?: string;
  route?: string;
}

@Component({
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDividerComponent, SgfidmIconComponent],
  selector: 'sgfidm-configuracion',
  styleUrl: './settings.component.scss',
  templateUrl: './settings.component.html',
})
export class SettingsComponent {
  // ToDo: Traducir Métodos, funciones y variables a Inglés
  private readonly router = inject(Router);
  private readonly mode = SettingsComponent.readMode();

  readonly info = signal('');

  // ToDo: En el modo Con Empleados se activa la opción Roles Y Permisos
  readonly opciones: ConfiguracionOpcion[] = [
    {
      id: 'CONF-02',
      title: 'Negocio',
      description: 'Nombre, Moneda, Modo de operación y datos de contacto.',
      meta: `Mi negocio · ${this.mode === 'solo' ? 'Solo' : this.mode === 'employees' ? 'Con Empleados' : 'Con Sucursales'}`,
      route: '/home/configure',
    },
    {
      id: 'CONF-04',
      title: 'Seguridad',
      description: 'Contraseñas, Bloqueos y Sessiones activas.',
      meta: 'Políticas predeterminadas',
      route: '/dashboard/settings/security',
    },
    {
      id: 'CONF-03',
      title: 'Métodos de pago',
      description: 'Métodos disponibles en el punto de venta.',
      meta: '3 métodos activos',
      route: '/dashboard/settings/payment-methods',
    },
    {
      id: 'PROD-05',
      title: 'Categorías de productos',
      description: 'Organiza tu catálogo por categorías.',
      route: '/products/categories',
    },
    {
      id: 'FIN-04',
      title: 'Categorías financieras',
      description: 'Agrupa tus ingresos y gastos.',
      route: '/finance/categories',
    },
    {
      id: 'NOT-03',
      title: 'Preferencias de notificaciones',
      description: 'Configura qué alerts recibes y cuándo.',
      route: '/dashboard/settings/notifications',
    },
    {
      id: 'AUTH-06',
      title: 'Mi perfil',
      description: 'Tu cuenta, email y teléfono vinculado.',
      route: '/dashboard/settings/my-profile',
    },
    {
      id: 'CONF-05',
      title: 'Auditoría',
      description: 'Historial de operaciones sensibles.',
      route: '/dashboard/settings/audit',
    },
    {
      id: 'CONF-07',
      title: 'Sessiones activas',
      description: 'Terminales con sesión vigente.',
      route: '/dashboard/settings/sessions',
    },
    {
      id: 'CONF-11',
      title: 'Comprobantes e impresión',
      description: 'Papel, formato e impresión automática.',
      route: '/dashboard/settings/comprobantes',
    },
  ];

  private static readMode(): string {
    try {
      return JSON.parse(localStorage.getItem('sgfidm-business') || '{}').mode || 'solo';
    } catch {
      return 'solo';
    }
  }

  open(opcion: ConfiguracionOpcion): void {
    if (opcion.route) {
      this.info.set('');
      this.router.navigateByUrl(opcion.route);
      return;
    }
    this.info.set(`ToDo ${opcion.id}: «${opcion.title}» pendiente de implementar.`);
  }
}


