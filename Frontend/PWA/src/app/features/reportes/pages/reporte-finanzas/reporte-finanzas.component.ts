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
import { enUltimos7Dias } from '../../reportes-filtros.utils';

/**
 * REP-05 — Reportes: Finanzas (Módulo 10), modo Solo. Canon Figma 1045:140893.
 * Distingue resultado comercial (valor económico) de flujo de efectivo (caja).
 *
 * REP-06/07, FIN-09 y POS-06 implementados: las filas enlazan al detalle
 * correspondiente. Queda la exportación remota cuando exista backend.
 */
@Component({
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmSelectComponent, ExportarModalComponent],
  selector: 'sgfidm-reporte-finanzas',
  templateUrl: './reporte-finanzas.component.html',
  styleUrl: './reporte-finanzas.component.scss',
})
export class ReporteFinanzasComponent {
  private readonly router = inject(Router);

  readonly aviso = signal('');
  readonly exportando = signal(false);

  readonly rangos = ['Todo el periodo', 'Últimos 7 días'];
  readonly tipos = ['Todos', 'Venta', 'Gasto', 'Ingreso'];
  readonly estados = ['Todos', 'Activo', 'Anulado'];
  readonly rango = signal(this.rangos[0]);
  readonly categoriaFiltro = signal('Todas');
  readonly tipoFiltro = signal('Todos');
  readonly estadoFiltro = signal('Todos');

  readonly categoriasFiltro = computed(() => ['Todas', ...new Set(this.movimientos.map((m) => m.categoria))]);
  readonly movimientosFiltrados = computed(() => {
    const categoria = this.categoriaFiltro();
    const tipo = this.tipoFiltro();
    const estado = this.estadoFiltro();
    const rango = this.rango();
    const fechas = this.movimientos.map((m) => m.fecha);
    return this.movimientos.filter(
      (m) =>
        (categoria === 'Todas' || m.categoria === categoria) &&
        (tipo === 'Todos' || m.tipo === tipo) &&
        (estado === 'Todos' || m.estado === estado) &&
        (rango === 'Todo el periodo' || enUltimos7Dias(m.fecha, fechas)),
    );
  });

  readonly resultado = [
    { etiqueta: 'INGRESOS POR VENTAS', valor: '$118,450' },
    { etiqueta: 'INGRESOS MANUALES', valor: '$10,000' },
    { etiqueta: 'INGRESOS TOTALES', valor: '$128,450' },
    { etiqueta: 'CMV', valor: '$52,100' },
    { etiqueta: 'UTILIDAD BRUTA', valor: '$76,350', estimada: true },
    { etiqueta: 'MARGEN BRUTO', valor: '59.4%' },
    { etiqueta: 'GASTOS', valor: '$34,200' },
    { etiqueta: 'UTILIDAD NETA', valor: '$42,150', estimada: true },
  ];

  readonly flujo = [
    { etiqueta: 'ENTRADAS DE CAJA', valor: '+$64,200.00' },
    { etiqueta: 'SALIDAS DE CAJA', valor: '−$45,550.00' },
    { etiqueta: 'FLUJO NETO DE EFECTIVO', valor: '+$18,650.00' },
  ];

  readonly ingresos = [
    { nombre: 'Ventas', monto: '$118,450', porcentaje: '92.2%' },
    { nombre: 'Manuales', monto: '$10,000', porcentaje: '7.8%' },
  ];

  readonly gastos = [
    { nombre: 'Insumos y mat. prima', monto: '$14,800', porcentaje: '43.3%' },
    { nombre: 'Servicios básicos', monto: '$8,200', porcentaje: '24.0%' },
    { nombre: 'Mantenimiento', monto: '$5,600', porcentaje: '16.4%' },
    { nombre: 'Sin categoría', monto: '$5,600', porcentaje: '16.3%' },
  ];

  readonly movimientos = [
    { codigo: 'VTA-00231', fecha: '31 oct', tipo: 'Venta', categoria: 'Ventas', concepto: 'Venta POS: Prensa francesa, Café altura', metodo: 'Efectivo', estado: 'Activo', monto: '+$580.00' },
    { codigo: 'GAS-00048', fecha: '30 oct', tipo: 'Gasto', categoria: 'Insumos y mat. prima', concepto: 'Compra leche entera y deslactosada', metodo: 'Efectivo', estado: 'Activo', monto: '−$384.00' },
    { codigo: 'ING-00018', fecha: '29 oct', tipo: 'Ingreso', categoria: 'Ingresos manuales', concepto: 'Venta de mobiliario y mesas en desuso', metodo: 'Transfer.', estado: 'Activo', monto: '+$4,500.00' },
    { codigo: 'VTA-00228', fecha: '28 oct', tipo: 'Venta', categoria: 'Ventas', concepto: 'Venta POS: Cold brew, Pan artesanal', metodo: 'Efectivo', estado: 'Anulado', monto: '$330.00' },
  ];

  limpiar(): void {
    this.rango.set(this.rangos[0]);
    this.categoriaFiltro.set('Todas');
    this.tipoFiltro.set('Todos');
    this.estadoFiltro.set('Todos');
    this.aviso.set('Filtros restablecidos a los valores por defecto.');
  }

  exportar(): void {
    this.aviso.set('');
    this.exportando.set(true);
  }

  cerrarExportar(): void {
    this.exportando.set(false);
  }

  confirmarExportar(solicitud: ExportacionSolicitud): void {
    registrarExportacion(solicitud);
    this.exportando.set(false);
    this.aviso.set(`Exportación de ${solicitud.reporte} registrada en el historial (REP-06).`);
  }

  verDetalle(codigo: string): void {
    this.aviso.set('');
    // Las ventas POS tienen detalle propio; el resto son movimientos financieros.
    if (codigo.startsWith('VTA-')) {
      this.router.navigate(['/pos/ventas', codigo]);
      return;
    }
    this.router.navigate(['/finanzas/movimientos', codigo]);
  }

  volver(): void {
    this.router.navigate(['/reportes']);
  }
}
