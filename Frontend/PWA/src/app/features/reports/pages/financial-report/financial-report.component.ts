import { Component, computed, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import {
  ExportarModalComponent,
  ExportacionSolicitud,
} from '../exportar-modal/exportar-modal.component';
import { registrarExportacion } from '../exportar-modal/exportar.utils';
import { enUltimos7Dias } from '../../reports-filters.utils';

/**
 * REP-05 — Reportes: Finanzas (Módulo 10), mode Solo. Canon Figma 1045:140893.
 * Distingue result comercial (valor económico) de flujo de efectivo (cash).
 *
 * REP-06/07, FIN-09 y POS-06 implementados: las filas enlazan al detail
 * correspondiente. Queda la exportación remota cuando exista backend.
 */
@Component({
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmSelectComponent, ExportarModalComponent],
  selector: 'sgfidm-reporte-finanzas',
  templateUrl: './financial-report.component.html',
  styleUrl: './financial-report.component.scss',
})
export class ReporteFinanzasComponent {
  private readonly router = inject(Router);

  readonly info = signal('');
  readonly exportando = signal(false);

  readonly rangos = ['Todo el periodo', 'Últimos 7 días'];
  readonly types = ['Todos', 'Venta', 'Gasto', 'Ingreso'];
  readonly estados = ['Todos', 'Activo', 'Anulado'];
  readonly rango = signal(this.rangos[0]);
  readonly categoriafilter = signal('Todas');
  readonly typefilter = signal('Todos');
  readonly estadofilter = signal('Todos');

  readonly categoriasfilter = computed(() => ['Todas', ...new Set(this.movimientos.map((m) => m.categoria))]);
  readonly movimientosFiltrados = computed(() => {
    const categoria = this.categoriafilter();
    const type = this.typefilter();
    const status = this.estadofilter();
    const rango = this.rango();
    const fechas = this.movimientos.map((m) => m.date);
    return this.movimientos.filter(
      (m) =>
        (categoria === 'Todas' || m.categoria === categoria) &&
        (type === 'Todos' || m.type === type) &&
        (status === 'Todos' || m.status === status) &&
        (rango === 'Todo el periodo' || enUltimos7Dias(m.date, fechas)),
    );
  });

  readonly result = [
    { etiqueta: 'INGRESOS POR VENTAS', valor: '$118,450' },
    { etiqueta: 'INGRESOS MANUALES', valor: '$10,000' },
    { etiqueta: 'INGRESOS TOTALES', valor: '$128,450' },
    { etiqueta: 'CMV', valor: '$52,100' },
    { etiqueta: 'UTILIDAD Broute', valor: '$76,350', estimada: true },
    { etiqueta: 'MARGEN BRUTO', valor: '59.4%' },
    { etiqueta: 'GASTOS', valor: '$34,200' },
    { etiqueta: 'UTILIDAD NETA', valor: '$42,150', estimada: true },
  ];

  readonly flujo = [
    { etiqueta: 'ENTRADAS DE cash', valor: '+$64,200.00' },
    { etiqueta: 'SALIDAS DE cash', valor: '−$45,550.00' },
    { etiqueta: 'FLUJO NETO DE EFECTIVO', valor: '+$18,650.00' },
  ];

  readonly ingresos = [
    { name: 'Ventas', monto: '$118,450', porcentaje: '92.2%' },
    { name: 'Manuales', monto: '$10,000', porcentaje: '7.8%' },
  ];

  readonly gastos = [
    { name: 'Insumos y mat. prima', monto: '$14,800', porcentaje: '43.3%' },
    { name: 'Servicios básicos', monto: '$8,200', porcentaje: '24.0%' },
    { name: 'Mantenimiento', monto: '$5,600', porcentaje: '16.4%' },
    { name: 'Sin categoría', monto: '$5,600', porcentaje: '16.3%' },
  ];

  readonly movimientos = [
    { code: 'VTA-00231', date: '31 oct', type: 'Venta', categoria: 'Ventas', concepto: 'Venta POS: Prensa francesa, Café altura', metodo: 'Efectivo', status: 'Activo', monto: '+$580.00' },
    { code: 'GAS-00048', date: '30 oct', type: 'Gasto', categoria: 'Insumos y mat. prima', concepto: 'Compra leche entera y deslactosada', metodo: 'Efectivo', status: 'Activo', monto: '−$384.00' },
    { code: 'ING-00018', date: '29 oct', type: 'Ingreso', categoria: 'Ingresos manuales', concepto: 'Venta de mobiliario y mesas en desuso', metodo: 'Transfer.', status: 'Activo', monto: '+$4,500.00' },
    { code: 'VTA-00228', date: '28 oct', type: 'Venta', categoria: 'Ventas', concepto: 'Venta POS: Cold brew, Pan artesanal', metodo: 'Efectivo', status: 'Anulado', monto: '$330.00' },
  ];

  limpiar(): void {
    this.rango.set(this.rangos[0]);
    this.categoriafilter.set('Todas');
    this.typefilter.set('Todos');
    this.estadofilter.set('Todos');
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

  verDetalle(code: string): void {
    this.info.set('');
    // Las ventas POS tienen detail propio; el resto son movimientos financieros.
    if (code.startsWith('VTA-')) {
      this.router.navigate(['/pos/ventas', code]);
      return;
    }
    this.router.navigate(['/finance/movimientos', code]);
  }

  volver(): void {
    this.router.navigate(['/reports']);
  }
}


