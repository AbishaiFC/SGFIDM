import { Component, computed, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../../../shared/components/molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import {
  ExportarModalComponent,
  ExportacionSolicitud,
} from '../exportar-modal/exportar-modal.component';
import { registrarExportacion } from '../exportar-modal/exportar.utils';
import { enUltimos7Dias } from '../../reports-filters.utils';

/**
 * REP-04 — Reportes: cash (Módulo 10), mode Solo. Canon Figma 1045:120203.
 * Las diferencias se muestran por sesión: un faltante no compensa un sobrante.
 *
 * CAJ-06 resumen de cierre y CAJ-08 detail de sesión implementados.
 * REP-05/06/07 están implementados (REP-07 genera CSV/XLS local).
 */
@Component({
  standalone: true,
  imports: [
    SgfidmPanelCardComponent,
    SgfidmIndicatorCardComponent,
    SgfidmButtonComponent,
    SgfidmSelectComponent,
    ExportarModalComponent,
  ],
  selector: 'sgfidm-reporte-cash',
  templateUrl: './cash-report.component.html',
  styleUrl: './cash-report.component.scss',
})
export class ReportecashComponent {
  private readonly router = inject(Router);

  readonly info = signal('');
  readonly exportando = signal(false);

  readonly rangos = ['Todo el periodo', 'Últimos 7 días'];
  readonly resultados = ['Todos', 'Cuadrada', 'Faltante', 'Sobrante', 'open'];
  readonly estadosSession = ['Todas', 'Cerrada', 'open'];
  readonly rango = signal(this.rangos[0]);
  readonly resultadofilter = signal('Todos');
  readonly estadoSession = signal('Todas');

  readonly SessionesFiltradas = computed(() => {
    const result = this.resultadofilter();
    const status = this.estadoSession();
    const rango = this.rango();
    const fechas = this.Sessiones.map((s) => s.date);
    return this.Sessiones.filter(
      (s) =>
        (result === 'Todos' || s.status === result) &&
        (status === 'Todas' || (status === 'open' ? s.status === 'open' : s.status !== 'open')) &&
        (rango === 'Todo el periodo' || enUltimos7Dias(s.date, fechas)),
    );
  });

  readonly indicadores = [
    { eyebrow: 'SessionES CERRADAS', value: '44' },
    { eyebrow: 'CON DIFERENCIA', value: '9 · 20.5%' },
    { eyebrow: 'DIFERENCIAS TOT.', value: '−$340.00' },
    { eyebrow: 'FALTANTES', value: '−$810.00' },
    { eyebrow: 'SOBRANTES', value: '+$470.00' },
    { eyebrow: 'ESPERADO TOTAL', value: '$58,200' },
    { eyebrow: 'CONTADO TOTAL', value: '$57,860' },
  ];

  readonly Sessiones = [
    { code: 'CAJ-018', date: '31 oct', esperado: '$2,240.00', contado: '$2,000.00', dif: '−$240.00', status: 'Faltante' },
    { code: 'CAJ-017', date: '30 oct', esperado: '$1,860.00', contado: '$1,860.00', dif: '$0.00', status: 'Cuadrada' },
    { code: 'CAJ-016', date: '29 oct', esperado: '$1,520.00', contado: '$1,700.00', dif: '+$180.00', status: 'Sobrante' },
    { code: 'CAJ-015', date: '28 oct', esperado: '—', contado: '—', dif: '—', status: 'open' },
    { code: 'CAJ-014', date: '27 oct', esperado: '$2,080.00', contado: '$1,910.00', dif: '−$170.00', status: 'Faltante' },
  ];

  readonly movimientos = [
    { code: 'MOVC-0107', date: '31 oct', motivo: 'Salida · Corrección de error', monto: '−$60.00', origen: 'AUTO' },
    { code: 'MOVC-0106', date: '28 oct', motivo: 'Entrada · Ingreso manual', monto: '+$120.00', origen: 'MANUAL' },
    { code: 'MOVC-0105', date: '24 oct', motivo: 'Salida · Gasto en efectivo', monto: '−$250.00', origen: 'MANUAL' },
  ];

  limpiar(): void {
    this.rango.set(this.rangos[0]);
    this.resultadofilter.set('Todos');
    this.estadoSession.set('Todas');
    this.info.set('filters restablecidos a los valores por defecto.');
  }

  exportar(): void {
    this.info.set('');
    this.exportando.set(true);
  }

  cerrarExportar(): void {
    this.exportando.set(false);
  }

  confirmarExportar(solicitud: ExportacionSolicitud): void {
    registrarExportacion(solicitud);
    this.exportando.set(false);
    this.info.set(`Exportación de ${solicitud.reporte} registrada en el historial (REP-06).`);
  }

  verSession(code: string): void {
    this.router.navigate(['/cash/Sessiones', code]);
  }

  volver(): void {
    this.router.navigate(['/reports']);
  }
}


