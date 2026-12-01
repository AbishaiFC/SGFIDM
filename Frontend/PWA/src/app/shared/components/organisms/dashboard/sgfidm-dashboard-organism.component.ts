import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { Component, computed, inject, input, signal } from '@angular/core';
import { Router } from '@angular/router';
import { RouterLink } from '@angular/router';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';
import { SgfidmEmptyStateComponent } from '../../molecules/empty-state/sgfidm-empty-state.component';
import { SgfidmSegmentedButtonComponent } from '../../molecules/segmented-button/sgfidm-segmented-button.component';
import { SgfidmIconButtonComponent } from '../../atoms/icon-button/sgfidm-icon-button.component';

/** DTO for dashboard indicators (unifies data interface). */
export interface IndicatorDto {
  eyebrow: string;
  value: string;
  delta: string;
}

/**
 * SgfidmDashboardOrganism — Operational dashboard (INICIO-03, Figma 1045:123202).
 *
 * Composes cash drawer status, indicators, "Requires your attention" alerts,
 * recent activity and quick actions using Design System molecules.
 */
@Component({
  selector: 'sgfidm-dashboard-organism',
  standalone: true,
  imports: [SgfidmIconComponent, 
    SgfidmIndicatorCardComponent,
    SgfidmPanelCardComponent,
    SgfidmButtonComponent,
    SgfidmEmptyStateComponent,
    SgfidmSegmentedButtonComponent,
    SgfidmIconButtonComponent,
    RouterLink,
  ],
  templateUrl: './sgfidm-dashboard-organism.component.html',
  styleUrl: './sgfidm-dashboard-organism.component.scss',
})
export class SgfidmDashboardOrganismComponent {
  private readonly router = inject(Router);

  indicators = input<IndicatorDto[]>([]);

  /** INICIO-03 'empty state' variant (Figma 1145:81907): no alerts or activity. */
  emptyState = input(false);

  readonly mode = SgfidmDashboardOrganismComponent.readMode();

  /** Main card reacts to cash session (CAJ-02 / CAJ-03). */
  readonly cashOpen = SgfidmDashboardOrganismComponent.isCashOpen();

  readonly alerts = [
    {
      title: 'Productos con bajo stock',
      detail: '8 productos por debajo del mínimo',
      route: '/inventario/alertas',
      accion: 'Ir a Inventario',
    },
    {
      title: 'Productos agotados',
      detail: '3 productos sin existencias',
      route: '/inventario/alertas',
      accion: 'Ir a Inventario',
    },
    {
      title: 'Caja pendiente de cierre',
      detail: 'La caja de ayer sigue abierta',
      route: '/caja',
      accion: 'Ir a Caja',
    },
  ].filter((alerta) => this.cashOpen || alerta.title !== 'Caja pendiente de cierre');

  readonly activity = [
    { title: 'Venta · $340', detail: 'Ana Martínez · 10:42' },
    { title: 'Gasto · $120', detail: 'Ana Martínez · 09:58' },
    { title: 'Inventario · Entrada', detail: 'Ana Martínez · 09:30' },
  ];

  // INICIO-06 (Solo): recent activity drawer with filters by operation type.
  readonly activityOpen = signal(false);
  readonly filter = signal('Todas');
  readonly filters = ['Todas', 'Ventas', 'Gastos', 'Inventario', 'Caja'];

  readonly operations = [
    { type: 'VENTA', title: 'Venta de mostrador · 3 artículos', detail: 'Ana Martínez · 10:42', importe: '$340' },
    { type: 'GASTO', title: 'Compra de bolsas y empaque', detail: 'Ana Martínez · 09:58', importe: '−$120' },
    { type: 'INVENTARIO', title: 'Entrada de 24 unidades · Café molido', detail: 'Ana Martínez · 09:30', importe: '—' },
    { type: 'CAJA', title: 'Apertura de caja · Fondo inicial', detail: 'Ana Martínez · 09:00', importe: '$500' },
    { type: 'VENTA', title: 'Venta de mostrador · 2 artículos', detail: 'Ana Martínez · Ayer, 18:12', importe: '$180' },
    { type: 'CAJA', title: 'Cierre de caja · Sin diferencia', detail: 'Ana Martínez · Ayer, 20:05', importe: '$0' },
  ];

  readonly filteredOperations = computed(() => {
    const filter = this.filter();
    if (filter === 'Todas') {
      return this.operations;
    }
    const type = filter.endsWith('s') ? filter.slice(0, -1) : filter;
    return this.operations.filter((op) => op.type === type.toUpperCase());
  });

  openActivity(): void {
    this.activityOpen.set(true);
  }

  closeActivity(): void {
    this.activityOpen.set(false);
  }

  selectFilter(filter: string): void {
    this.filter.set(filter);
  }

  navigate(route: string): void {
    this.router.navigate([route]);
  }

  private static readMode(): string {
    try {
      const business = JSON.parse(localStorage.getItem('sgfidm-negocio') || '{}');
      return business.mode === 'solo' ? 'Modo Solo' : 'Modo Con Empleados';
    } catch {
      return 'Modo Con Empleados';
    }
  }

  private static isCashOpen(): boolean {
    try {
      return !!localStorage.getItem('sgfidm-caja-abierta');
    } catch {
      return false;
    }
  }
}
