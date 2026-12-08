import { Component, computed, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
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
 * REP-02 — Reportes: Ventas (Módulo 10), mode Solo. Canon Figma 1045:141817.
 * Solo consulta: no registra, edita ni anula operations. reports.view / export.
 *
 * REP-03..05 y REP-06/07 implementados; quedan los filters por branch de otros modos.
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
  selector: 'sgfidm-reporte-ventas',
  templateUrl: './sales-report.component.html',
  styleUrl: './sales-report.component.scss',
})
export class ReporteVentasComponent {
  private readonly router = inject(Router);

  readonly detalleAbierto = signal(true);
  readonly info = signal('');
  readonly exportando = signal(false);

  // filters reales sobre los data del reporte (sin controles decorativos).
  readonly rangos = ['Todo el periodo', 'Últimos 7 días'];
  readonly estados = ['Todas', 'Completada', 'Cancelada'];
  readonly rango = signal(this.rangos[0]);
  readonly metodofilter = signal('Todos');
  readonly estadofilter = signal('Todas');
  readonly productofilter = signal('Todos');

  readonly metodosfilter = computed(() => ['Todos', ...this.metodos.map((m) => m.name)]);
  readonly productosfilter = computed(() => ['Todos', ...this.productos.map((p) => p.name)]);
  readonly metodosFiltrados = computed(() =>
    this.metodofilter() === 'Todos' ? this.metodos : this.metodos.filter((m) => m.name === this.metodofilter()),
  );
  readonly productosFiltrados = computed(() =>
    this.productofilter() === 'Todos'
      ? this.productos
      : this.productos.filter((p) => p.name === this.productofilter()),
  );
  readonly ventasFiltradas = computed(() => {
    const metodo = this.metodofilter();
    const status = this.estadofilter();
    const rango = this.rango();
    const fechas = this.ventas.map((v) => v.date);
    return this.ventas.filter(
      (v) =>
        (metodo === 'Todos' || v.metodo === metodo) &&
        (status === 'Todas' || v.status === status) &&
        (rango === 'Todo el periodo' || enUltimos7Dias(v.date, fechas)),
    );
  });

  readonly indicadores = [
    { eyebrow: 'VENTAS TOTALES', value: '$184,560.00' },
    { eyebrow: 'TRANSactions', value: '1,284' },
    { eyebrow: 'TICKET PROMEDIO', value: '$143.77' },
    { eyebrow: 'DESCUENTOS', value: '$4,230.00' },
    { eyebrow: 'DEVOLUCIONES', value: '−$6,420.00' },
    { eyebrow: 'CANCELACIONES', value: '−$12,300.00' },
  ];

  readonly metodos = [
    { name: 'Efectivo', monto: '$98,300.00', porcentaje: '53.3%' },
    { name: 'Tarjeta', monto: '$61,240.00', porcentaje: '33.2%' },
    { name: 'Transferencia', monto: '$25,020.00', porcentaje: '13.5%' },
  ];

  readonly productos = [
    { name: productoMock('PROD-019').name, code: 'PROD-019', unidades: 420, ingresos: '$49,300', porcentaje: '26.2%' },
    { name: productoMock('PROD-018').name, code: 'PROD-018', unidades: 310, ingresos: '$39,800', porcentaje: '21.6%' },
    { name: 'Pan artesanal · pieza', code: 'PROD-031', unidades: 380, ingresos: '$15,200', porcentaje: '8.2%' },
    { name: productoMock('PROD-067').name, code: 'PROD-067', unidades: 150, ingresos: '$12,400', porcentaje: '6.7%' },
    { name: 'Taza térmica · acero', code: 'PROD-052', unidades: 64, ingresos: '$11,800', porcentaje: '6.4%' },
  ];

  readonly ventas = [
    { code: 'VTA-00231', date: '31 oct', metodo: 'Efectivo', total: '$580.00', status: 'Completada' },
    { code: 'VTA-00229', date: '30 oct', metodo: 'Efectivo', total: '$1,250.00', status: 'Completada' },
  ];

  limpiar(): void {
    this.rango.set(this.rangos[0]);
    this.metodofilter.set('Todos');
    this.estadofilter.set('Todas');
    this.productofilter.set('Todos');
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

  volver(): void {
    this.router.navigate(['/reports']);
  }
}


