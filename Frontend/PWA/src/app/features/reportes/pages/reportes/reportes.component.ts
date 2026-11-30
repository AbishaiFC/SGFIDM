import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

interface ReporteCard {
  id: string;
  titulo: string;
  descripcion: string;
}

/**
 * REP-01 — Reportes: Centro de reportes (Módulo 10), modo Solo (Figma 1145:86225).
 *
 * Los reportes son de solo consulta (spec §12.2). Las tarjetas usan PanelCard
 * (molécula) y el botón de encabezado usa Button (átomo, sin envoltorio superior).
 *
 * REP-02..05 y REP-06 están implementados y navegan desde esta pantalla.
 * REP-07 implementado: el historial descarga CSV/XLS local y registra metadatos.
 * OTROS MODOS: reports.view / reports.export por rol; en Sucursales el reporte de
 * inventario respeta la sucursal activa.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmPanelCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-reportes',
  styleUrl: './reportes.component.scss',
  templateUrl: './reportes.component.html',
})
export class ReportesComponent {
  private readonly router = inject(Router);

  readonly reportes: ReporteCard[] = [
    {
      id: 'REP-02',
      titulo: 'Ventas',
      descripcion: 'Análisis de ventas por periodo, producto y método de pago.',
    },
    {
      id: 'REP-03',
      titulo: 'Inventario',
      descripcion: 'Existencias, movimientos y ajustes por producto.',
    },
    {
      id: 'REP-04',
      titulo: 'Caja',
      descripcion: 'Sesiones, movimientos, cierres y diferencias de efectivo.',
    },
    {
      id: 'REP-05',
      titulo: 'Finanzas',
      descripcion: 'Ingresos, gastos, utilidad y flujo de efectivo.',
    },
  ];

  readonly aviso = signal('');

  abrir(id: string): void {
    const rutas: Record<string, string> = {
      'REP-02': '/reportes/ventas',
      'REP-03': '/reportes/inventario',
      'REP-04': '/reportes/caja',
      'REP-05': '/reportes/finanzas',
    };
    if (rutas[id]) {
      this.router.navigate([rutas[id]]);
      return;
    }
    this.aviso.set(`ToDo ${id}: reporte pendiente de implementar.`);
  }

  historial(): void {
    this.router.navigate(['/reportes/exportaciones']);
  }

  irAlInicio(): void {
    this.router.navigate(['/dashboard']);
  }
}
