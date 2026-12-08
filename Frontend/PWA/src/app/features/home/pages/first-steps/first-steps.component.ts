import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

interface Paso {
  numero: number;
  title: string;
  description: string;
  route?: string;
}

/** INICIO-02 — Dashboard de primeros pasos (status pending_first_sale, §3.1). */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmPanelCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-primeros-pasos',
  styleUrl: './first-steps.component.scss',
  templateUrl: './first-steps.component.html',
})
export class PrimerosPasosComponent {
  private readonly router = inject(Router);

  readonly pasos: Paso[] = [
    {
      numero: 1,
      title: 'Agrega tu primer producto',
      description: 'Crea el catálogo mínimo para poder vender.',
      route: '/products/registrar',
    },
    {
      numero: 2,
      title: 'Abre tu cash',
      description: 'Registra el fondo inicial y empieza la jornada.',
      route: '/cash/open',
    },
    {
      numero: 3,
      title: 'Registra tu primera venta',
      description: 'Al confirmarla, el panel pasa a mode operativo.',
      route: '/pos',
    },
    {
      numero: 4,
      title: 'Registra tu primer gasto',
      description: 'Recomendado; no es obligatorio para operar.',
      route: '/finance/expenses/registrar',
    },
  ];

  readonly completados = signal<number[]>(PrimerosPasosComponent.leerCompletados());
  readonly mode = PrimerosPasosComponent.readMode();

  get total(): number {
    return this.completados().length;
  }

  get avance(): string {
    if (this.total === 0) {
      return 'Aún no hay progreso registrado';
    }
    const siguiente = this.pasos.find((p) => !this.completados().includes(p.numero));
    return siguiente
      ? `Tu paso ${siguiente.numero} está listo. Continúa con: ${siguiente.title}.`
      : '¡Todos los pasos completados! Ya puedes operar con normalidad.';
  }

  estadoPaso(numero: number): 'Completado' | 'Siguiente paso' | 'Pendiente' {
    if (this.completados().includes(numero)) {
      return 'Completado';
    }
    const pendientes = this.pasos.filter((p) => !this.completados().includes(p.numero));
    return pendientes[0]?.numero === numero ? 'Siguiente paso' : 'Pendiente';
  }

  abrirPaso(paso: Paso): void {
    if (paso.route) {
      this.router.navigate([paso.route]);
      return;
    }
    this.completar(paso.numero);
  }

  completar(numero: number): void {
    if (!this.completados().includes(numero)) {
      this.completados.set([...this.completados(), numero]);
    }
  }

  onOcultarGuia(): void {
    this.router.navigate(['/dashboard']);
  }

  onConfiguracion(): void {
    this.router.navigate(['/dashboard/settings']);
  }

  /** INICIO-02: el alta del primer producto/gasto (PROD-02 / FIN-08) marca los pasos 1 y 4. */
  private static leerCompletados(): number[] {
    try {
      const completados: number[] = [];
      if (localStorage.getItem('sgfidm-primer-producto') === 'true') completados.push(1);
      if (localStorage.getItem('sgfidm-primer-gasto') === 'true') completados.push(4);
      return completados;
    } catch {
      return [];
    }
  }

  private static readMode(): string {
    try {
      const business = JSON.parse(localStorage.getItem('sgfidm-business') || '{}');
      return business.mode === 'solo' ? 'mode Solo' : 'mode Con Empleados';
    } catch {
      return 'mode Con Empleados';
    }
  }
}


