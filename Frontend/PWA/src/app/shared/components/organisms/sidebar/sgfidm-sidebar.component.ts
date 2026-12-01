import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { Component, computed, inject, input, output, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { Router } from '@angular/router';
import { SgfidmSidebarItemComponent } from '../../molecules/sidebar-item/sgfidm-sidebar-item.component';
import { SgfidmIconButtonComponent } from '../../atoms/icon-button/sgfidm-icon-button.component';
import { SgfidmAvatarComponent } from '../../atoms/avatar/sgfidm-avatar.component';
import { SgfidmDividerComponent } from '../../atoms/divider/sgfidm-divider.component';

export type SidebarRole = 'Empleado' | 'Almacenista' | 'Supervisor' | 'Administrador';
export type SidebarMode = 'solo' | 'employees' | 'branches';
export type SidebarState = 'expanded' | 'icon-only';

interface NavItem {
  id: string;
  label: string;
  icon: string;
  route: string;
  group: number;
}

/**
 * SgfidmSidebar — Backoffice lateral navigation organism (Ficha 366:15636).
 *
 * Canonical: 248 px expanded / 80 px icon-only · INKO + business name ·
 * three groups separated by dividers · footer with avatar, role and notifications.
 * Items are the SgfidmSidebarItemComponent molecule.
 *
 * Visibility: defined by ROLE (four roles from the fiche) and OPERATION MODE
 * (solo | employees | branches). In Solo mode, Branches and Employees are hidden.
 *
 * Finance points to FIN-01 (with FIN-08 from its actions), Reports to REP-01,
 * Inventory to INV-01, Employees to EMP-01 and Branches to SUC-01.
 */
@Component({
  selector: 'sgfidm-sidebar',
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmSidebarItemComponent, SgfidmIconButtonComponent, SgfidmDividerComponent, SgfidmAvatarComponent],
  templateUrl: './sgfidm-sidebar.component.html',
  styleUrl: './sgfidm-sidebar.component.scss',
  host: {
    '[class.sgfidm-sidebar--icono]': "state() === 'icon-only'",
    '[style.width.px]': "state() === 'icon-only' ? 80 : 248",
  },
})
export class SgfidmSidebarComponent {
  private readonly router = inject(Router);

  role = input<SidebarRole | string>('Administrador');
  mode = input<SidebarMode | string>('solo');
  businessName = input('Mi negocio');
  userName = input('Ana López');
  employeeCode = input('EMP-003');
  state = input<SidebarState>('expanded');
  notifications = input(7);

  readonly toggle = output<void>();
  readonly logout = output<void>();
  readonly url = signal(this.router.url);

  private readonly items: NavItem[] = [
    { id: 'home', label: 'Inicio', icon: 'home', route: '/dashboard', group: 1 },
    { id: 'products', label: 'Productos', icon: 'shopping_bag', route: '/productos', group: 1 },
    { id: 'inventory', label: 'Inventario', icon: 'inventory_2', route: '/inventario', group: 1 },
    { id: 'pos', label: 'POS', icon: 'point_of_sale', route: '/pos', group: 1 },
    { id: 'cash', label: 'Caja', icon: 'payments', route: '/caja', group: 1 },
    { id: 'reports', label: 'Reportes', icon: 'bar_chart', route: '/reportes', group: 2 },
    { id: 'finance', label: 'Finanzas', icon: 'attach_money', route: '/finanzas', group: 2 },
    { id: 'branches', label: 'Sucursales', icon: 'storefront', route: '/sucursales', group: 3 },
    { id: 'employees', label: 'Empleados', icon: 'groups', route: '/empleados', group: 3 },
    { id: 'settings', label: 'Configuración', icon: 'settings', route: '/dashboard/configuracion', group: 3 },
  ];

  /** Visibility by role according to Figma fiche (28 variants). */
  private readonly porRol: Record<string, string[]> = {
    Empleado: ['home', 'products', 'inventory', 'pos', 'cash'],
    Almacenista: ['home', 'products', 'inventory'],
    Supervisor: ['home', 'products', 'inventory', 'pos', 'cash', 'reports', 'finance'],
    Administrador: this.items.map((i) => i.id),
  };

  /** Visibility by mode: Solo has no employees or branches. */
  private readonly ocultosPorModo: Record<string, string[]> = {
    solo: ['branches', 'employees'],
    employees: ['branches'],
    branches: [],
  };

  readonly visibles = computed(() => {
    const permitidos = this.porRol[this.role()] ?? this.porRol['Empleado'];
    const ocultos = this.ocultosPorModo[this.mode()] ?? [];
    return this.items.filter((i) => permitidos.includes(i.id) && !ocultos.includes(i.id));
  });

  readonly grupos = computed(() => {
    const visibles = this.visibles();
    return [1, 2, 3]
      .map((numero) => ({ numero, items: visibles.filter((i) => i.group === numero) }))
      .filter((grupo) => grupo.items.length > 0)
      .map((grupo, indice) => ({ ...grupo, divisor: indice > 0 }));
  });

  readonly layout = computed<SidebarState>(() => this.state());
  readonly initials = computed(() =>
    this.userName()
      .split(' ')
      .map((parte) => parte[0])
      .join('')
      .slice(0, 2)
      .toUpperCase(),
  );
  readonly roleDisplayed = computed(() => {
    const role = this.role();
    return role === 'Empleado' ? 'Empleado' : role;
  });

  constructor() {
    this.router.events.pipe(takeUntilDestroyed()).subscribe(() => this.url.set(this.router.url));
  }

  isActive(item: NavItem): boolean {
    if (!item.route) return false;
    const url = this.url();
    if (item.route === '/dashboard') {
      return url === '/dashboard' || url.startsWith('/inicio');
    }
    return url === item.route || url.startsWith(`${item.route}/`);
  }

  navigate(route: string | undefined): void {
    if (route) {
      this.router.navigate([route]);
    }
  }

  openNotifications(): void {
    this.router.navigate(['/notificaciones']);
  }
}
