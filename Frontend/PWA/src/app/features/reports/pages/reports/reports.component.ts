import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

interface ReporteCard {
  id: string;
  title: string;
  description: string;
}

/**
 * REP-01 — Reportes: Centro de reports (Módulo 10), mode Solo (Figma 1145:86225).
 *
 * Los reports son de solo consulta (spec §12.2). Las tarjetas usan PanelCard
 * (molécula) y el botón de encabezado usa Button (átomo, sin envoltorio superior).
 *
 * REP-02..05 y REP-06 están implementados y navegan desde esta pantalla.
 * REP-07 implementado: el historial descarga CSV/XLS local y registra metadata.
 * OTROS MODOS: reports.view / reports.export por rol; en branches el reporte de
 * inventario respeta la branch activa.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmPanelCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-reports',
  styleUrl: './reports.component.scss',
  templateUrl: './reports.component.html',
})
export class ReportesComponent {
  private readonly router = inject(Router);

  readonly reports: ReporteCard[] = [
    {
      id: 'REP-02',
      title: 'Ventas',
      description: 'Análisis de ventas por periodo, producto y método de pago.',
    },
    {
      id: 'REP-03',
      title: 'Inventario',
      description: 'Existencias, movimientos y ajustes por producto.',
    },
    {
      id: 'REP-04',
      title: 'cash',
      description: 'Sessiones, movimientos, cierres y diferencias de efectivo.',
    },
    {
      id: 'REP-05',
      title: 'Finanzas',
      description: 'Ingresos, gastos, utilidad y flujo de efectivo.',
    },
  ];

  readonly info = signal('');

  open(id: string): void {
    const routes: Record<string, string> = {
      'REP-02': '/reports/ventas',
      'REP-03': '/reports/inventory',
      'REP-04': '/reports/cash',
      'REP-05': '/reports/finance',
    };
    if (routes[id]) {
      this.router.navigate([routes[id]]);
      return;
    }
    this.info.set(`ToDo ${id}: reporte pendiente de implementar.`);
  }

  historial(): void {
    this.router.navigate(['/reports/exports']);
  }

  irAlInicio(): void {
    this.router.navigate(['/dashboard']);
  }
}


