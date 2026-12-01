import { Component, inject, signal } from '@angular/core';
import { RouterOutlet, Router } from '@angular/router';
import { SgfidmSidebarComponent, SidebarState } from './shared/components/organisms/sidebar/sgfidm-sidebar.component';

interface NavigationContext {
  role: string;
  mode: string;
  businessName: string;
  userName: string;
  employeeCode: string;
}

@Component({
  imports: [RouterOutlet, SgfidmSidebarComponent],
  selector: 'sgfidm-root',
  styleUrl: './app.scss',
  templateUrl: './app.html',
})
export class App {
  protected readonly title = 'Inko';
  private readonly router = inject(Router);

  readonly isAuthRoute = signal(false);
  /** On mobile it starts as an 80 px rail; when expanded it becomes an overlay drawer. */
  readonly sidebarState = signal<SidebarState>(
    typeof window !== 'undefined' && window.innerWidth <= 767 ? 'icon-only' : 'expanded',
  );
  readonly context = signal<NavigationContext>(App.readContext());

  constructor() {
    this.update();
    this.router.events.subscribe(() => this.update());
  }

  toggleSidebar(): void {
    this.sidebarState.update((state) => (state === 'expanded' ? 'icon-only' : 'expanded'));
  }

  logout(): void {
    try {
      localStorage.removeItem('sgfidm-sesion');
      localStorage.removeItem('sgfidm-usuario');
    } catch {
      // No storage: context is cleared in memory on reload.
    }
    this.context.set(App.readContext());
    this.router.navigate(['/auth/login']);
  }

  private update(): void {
    this.isAuthRoute.set(this.noSidebar(this.router.url));
    this.context.set(App.readContext());
  }

  /**
   * Auth, initial configuration and POS are full-screen flows, without Sidebar.
   * In POS (Figma 1145:82203) the terminal occupies full width and shows its own header.
   */
  private noSidebar(url: string): boolean {
    return (
      url.startsWith('/auth') || url.startsWith('/inicio/configurar') || url.startsWith('/pos')
    );
  }

  /** Role and mode live in the session and in the business configuration (localStorage). */
  private static readContext(): NavigationContext {
    try {
      const negocio = JSON.parse(localStorage.getItem('sgfidm-negocio') || '{}');
      const sesion = JSON.parse(localStorage.getItem('sgfidm-sesion') || '{}');
      const usuario = JSON.parse(localStorage.getItem('sgfidm-usuario') || '{}');
      const role = sesion.rol || 'Administrador';
      return {
        role,
        mode: negocio.modo || 'solo',
        businessName: negocio.nombre || 'Mi negocio',
        userName: usuario.nombre || (role === 'Cajero' ? 'Cajero' : 'Ana López'),
        employeeCode: sesion.empleadoCodigo || 'EMP-003',
      };
    } catch {
      return {
        role: 'Administrador',
        mode: 'solo',
        businessName: 'Mi negocio',
        userName: 'Ana López',
        employeeCode: 'EMP-003',
      };
    }
  }
}
