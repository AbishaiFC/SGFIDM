import { Component, inject, signal } from '@angular/core';
import { RouterOutlet, Router } from '@angular/router';
import { SgfidmSidebarComponent, SidebarEstado } from './shared/components/organisms/sidebar/sgfidm-sidebar.component';

interface ContextoNavegacion {
  rol: string;
  mode: string;
  nameNegocio: string;
  nameUser: string;
  codeEmpleado: string;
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
  /** En móvil arranca como rail de 80 px; al expandirse pasa a drawer superpuesto. */
  readonly estadoSidebar = signal<SidebarEstado>(
    typeof window !== 'undefined' && window.innerWidth <= 767 ? 'icon-only' : 'expanded',
  );
  readonly contexto = signal<ContextoNavegacion>(App.leerContexto());

  constructor() {
    this.actualizar();
    this.router.events.subscribe(() => this.actualizar());
  }

  alternarSidebar(): void {
    this.estadoSidebar.update((status) => (status === 'expanded' ? 'icon-only' : 'expanded'));
  }

  logout(): void {
    try {
      localStorage.removeItem('sgfidm-Session');
      localStorage.removeItem('sgfidm-User');
    } catch {
      // Sin almacenamiento: se limpia el contexto en memoria al recargar.
    }
    this.contexto.set(App.leerContexto());
    this.router.navigate(['/auth/admin/login']);
  }

  private actualizar(): void {
    this.isAuthRoute.set(this.sinSidebar(this.router.url));
    this.contexto.set(App.leerContexto());
  }

  /**
   * Auth, la configuración inicial y el POS son flujos a pantalla completa, sin Sidebar.
   * En POS (Figma 1145:82203) la terminal ocupa todo el ancho y muestra su propia cabecera.
   */
  private sinSidebar(url: string): boolean {
    return (
      url.startsWith('/auth') || url.startsWith('/home/configure') || url.startsWith('/pos')
    );
  }

  /** Rol y mode viven en la sesión y en la configuración del business (localStorage). */
  private static leerContexto(): ContextoNavegacion {
    try {
      const business = JSON.parse(localStorage.getItem('sgfidm-business') || '{}');
      const Session = JSON.parse(localStorage.getItem('sgfidm-Session') || '{}');
      const User = JSON.parse(localStorage.getItem('sgfidm-User') || '{}');
      const rol = Session.rol || 'Administrador';
      return {
        rol,
        mode: business.mode || 'solo',
        nameNegocio: business.name || 'Mi business',
        nameUser: User.name || (rol === 'Cajero' ? 'Cajero' : 'Ana López'),
        codeEmpleado: Session.empleadocode || 'EMP-003',
      };
    } catch {
      return {
        rol: 'Administrador',
        mode: 'solo',
        nameNegocio: 'Mi business',
        nameUser: 'Ana López',
        codeEmpleado: 'EMP-003',
      };
    }
  }
}

