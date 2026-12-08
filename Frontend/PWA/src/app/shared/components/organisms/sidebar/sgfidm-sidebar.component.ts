import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { Component, computed, inject, input, output, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { Router } from '@angular/router';
import { SgfidmSidebarItemComponent } from '../../molecules/sidebar-item/sgfidm-sidebar-item.component';
import { SgfidmIconButtonComponent } from '../../atoms/icon-button/sgfidm-icon-button.component';
import { SgfidmAvatarComponent } from '../../atoms/avatar/sgfidm-avatar.component';
import { SgfidmDividerComponent } from '../../atoms/divider/sgfidm-divider.component';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';

export type SidebarRol = 'employee' | 'Almacenista' | 'Supervisor' | 'Administrador';
export type SidebarModo = 'solo' | 'employees' | 'branches';
export type SidebarEstado = 'expanded' | 'icon-only';

interface NavItem {
  id: string;
  label: string;
  icon: string;
  route: string;
  grupo: number;
}

@Component({
  selector: 'sgfidm-sidebar',
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmSidebarItemComponent, SgfidmIconButtonComponent, SgfidmDividerComponent, SgfidmAvatarComponent, SgfidmButtonComponent],
  templateUrl: './sgfidm-sidebar.component.html',
  styleUrl: './sgfidm-sidebar.component.scss',
  host: {
    '[class.sgfidm-sidebar--icono]': "status() === 'icon-only'",
    '[style.width.px]': "status() === 'icon-only' ? 80 : 248",
  },
})
export class SgfidmSidebarComponent {
  private readonly router = inject(Router);

  rol = input<SidebarRol | string>('Administrador');
  mode = input<SidebarModo | string>('solo');
  nameNegocio = input('Mi business');
  nameUser = input('Ana López');
  codeEmpleado = input('EMP-003');
  status = input<SidebarEstado>('expanded');
  notificaciones = input(7);

  readonly alternar = output<void>();
  readonly logout = output<void>();
  readonly url = signal(this.router.url);

  private readonly items: NavItem[] = [
    { id: 'home', label: 'Inicio', icon: 'home', route: '/dashboard', grupo: 1 },
    { id: 'products', label: 'Productos', icon: 'shopping_bag', route: '/products', grupo: 1 },
    { id: 'inventory', label: 'Inventario', icon: 'inventory_2', route: '/inventory', grupo: 1 },
    { id: 'pos', label: 'POS', icon: 'point_of_sale', route: '/pos', grupo: 1 },
    { id: 'cash', label: 'Caja', icon: 'payments', route: '/cash', grupo: 1 },
    { id: 'reports', label: 'Reportes', icon: 'bar_chart', route: '/reports', grupo: 2 },
    { id: 'finance', label: 'Finanzas', icon: 'attach_money', route: '/finance', grupo: 2 },
    { id: 'branches', label: 'Sucursales', icon: 'storefront', route: '/branches', grupo: 3 },
    { id: 'employees', label: 'Empleados', icon: 'groups', route: '/employees', grupo: 3 },
    { id: 'settings', label: 'Configuración', icon: 'settings', route: '/dashboard/settings', grupo: 3 },
  ];

  /** Visibilidad por rol según la ficha de Figma (28 variantes). */
  private readonly porRol: Record<string, string[]> = {
    employee: ['home', 'products', 'inventory', 'pos', 'cash'],
    Almacenista: ['home', 'products', 'inventory'],
    Supervisor: ['home', 'products', 'inventory', 'pos', 'cash', 'reports', 'finance'],
    Administrador: this.items.map((i) => i.id),
  };

  /** Visibilidad por mode: Solo no tiene employees ni branches. */
  private readonly ocultosPorModo: Record<string, string[]> = {
    solo: ['branches', 'employees'],
    employees: ['branches'],
    branches: [],
  };

  readonly visibles = computed(() => {
    const permitidos = this.porRol[this.rol()] ?? this.porRol['employee'];
    const ocultos = this.ocultosPorModo[this.mode()] ?? [];
    return this.items.filter((i) => permitidos.includes(i.id) && !ocultos.includes(i.id));
  });

  readonly grupos = computed(() => {
    const visibles = this.visibles();
    return [1, 2, 3]
      .map((numero) => ({ numero, items: visibles.filter((i) => i.grupo === numero) }))
      .filter((grupo) => grupo.items.length > 0)
      .map((grupo, indice) => ({ ...grupo, divisor: indice > 0 }));
  });

  readonly layout = computed<SidebarEstado>(() => this.status());
  readonly iniciales = computed(() =>
    this.nameUser()
      .split(' ')
      .map((parte) => parte[0])
      .join('')
      .slice(0, 2)
      .toUpperCase(),
  );
  readonly rolMostrado = computed(() => {
    const rol = this.rol();
    return rol === 'employee' ? 'employee' : rol;
  });

  constructor() {
    this.router.events.pipe(takeUntilDestroyed()).subscribe(() => this.url.set(this.router.url));
  }

  activo(item: NavItem): boolean {
    if (!item.route) return false;
    const url = this.url();
    if (item.route === '/dashboard') {
      return url === '/dashboard' || url.startsWith('/home');
    }
    return url === item.route || url.startsWith(`${item.route}/`);
  }

  navegar(route: string | undefined): void {
    if (route) {
      this.router.navigate([route]);
    }
  }

  abrirNotificaciones(): void {
    this.router.navigate(['/notifications']);
  }
}

