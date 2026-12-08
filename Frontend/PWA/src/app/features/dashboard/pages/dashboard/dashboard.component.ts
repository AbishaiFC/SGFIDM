import { Component, computed, inject, input, signal } from '@angular/core';
import { Router, RouterLink } from '@angular/router';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmSegmentedButtonComponent } from '../../../../shared/components/molecules/segmented-button/sgfidm-segmented-button.component';
import { SgfidmIconButtonComponent } from '../../../../shared/components/atoms/icon-button/sgfidm-icon-button.component';
import { SgfidmIconComponent } from '../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmIndicatorCardComponent } from '../../../../shared/components/molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmEmptyStateComponent } from '../../../../shared/components/molecules/empty-state/sgfidm-empty-state.component';

const DEFAULT_INDICATORS: IndicatorDTO[] = [
  { eyebrow: 'VENTAS DEL DÍA', value: '$6,240', delta: '+12% vs ayer' },
  { eyebrow: 'TRANSACCIONES', value: '18', delta: '+3 vs ayer' },
  { eyebrow: 'INGRESOS − GASTOS', value: '$4,210', delta: 'Ingresos $6,240 · Gastos $2,030' },
  { eyebrow: 'UTILIDAD BRUTA ESTIMADA', value: '$3,180', delta: '' },
];

export interface IndicatorDTO {
  eyebrow: string;
  value: string;
  delta: string;
}


@Component({
  standalone: true,
  imports: [SgfidmButtonComponent, SgfidmSegmentedButtonComponent, SgfidmIconComponent, SgfidmIndicatorCardComponent, SgfidmPanelCardComponent, SgfidmEmptyStateComponent, RouterLink, SgfidmIconButtonComponent],
  selector: 'sgfidm-dashboard',
  styleUrl: './dashboard.component.scss',
  templateUrl: './dashboard.component.html',
})
export class DashboardComponent {
  private readonly router = inject(Router);

  name = 'Ana';
  businessName = 'Mi negocio';
  currentDate = 'Lunes, 9 de Noviembre';
  openCashTime = '9:00 AM';
  transactionsCount = 18;
  cashAccount = '$1240';

  indicators = input<IndicatorDTO[]>(DEFAULT_INDICATORS);

  emptyState = input(false);

  readonly mode = DashboardComponent.readMode();

  readonly cashOpen = DashboardComponent.readCashOpen();

  readonly alerts = [
    {
      title: 'Productos con bajo stock',
      detail: '8 productos por debajo del mínimo',
      route: '/inventory/alerts',
      action: 'Ir a Inventario',
    },
    {
      title: 'Productos agotados',
      detail: '3 productos sin existencias',
      route: '/inventory/alerts',
      action: 'Ir a Inventario',
    },
    {
      title: 'Caja pendiente de cierre',
      detail: 'La Caja de ayer sigue abierta',
      route: '/cash',
      action: 'Ir a Caja',
    },
  ].filter((alert) => this.cashOpen || alert.title !== 'Caja pendiente de cierre');

  readonly activity = [
    { title: 'Venta · $340', detail: 'Ana Martínez · 10:42' },
    { title: 'Gasto · $120', detail: 'Ana Martínez · 09:58' },
    { title: 'Inventario · Entrada', detail: 'Ana Martínez · 09:30' },
  ];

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

  readonly operationsFilter = computed(() => {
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

  // ToDo: mode también puede ser `mode con Sucursales`
  // Este mode en esta vista habilita un Dropdown para seleccionar alguna de las sucursales
  private static readMode(): string {
    try {
      const business = JSON.parse(localStorage.getItem('sgfidm-business') || '{}');
      return business.mode === 'solo' ? 'Modo Solo' : 'Modo Con Empleados';
    } catch {
      return 'Modo Con Empleados';
    }
  }

  private static readCashOpen(): boolean {
    try {
      return !!localStorage.getItem('sgfidm-cash-open');
    } catch {
      return false;
    }
  }
}
