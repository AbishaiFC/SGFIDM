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
import { enUltimos7Dias } from '../../reportes-filtros.utils';

/**
 * REP-02 — Reportes: Ventas (Módulo 10), modo Solo. Canon Figma 1045:141817.
 * Solo consulta: no registra, edita ni anula operaciones. reports.view / export.
 *
 * REP-03..05 y REP-06/07 implementados; quedan los filtros por sucursal de otros modos.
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
  templateUrl: './reporte-ventas.component.html',
  styleUrl: './reporte-ventas.component.scss',
})
export class ReporteVentasComponent {
  private readonly router = inject(Router);

  readonly detalleAbierto = signal(true);
  readonly aviso = signal('');
  readonly exportando = signal(false);

  // Filtros reales sobre los datos del reporte (sin controles decorativos).
  readonly rangos = ['Todo el periodo', 'Últimos 7 días'];
  readonly estados = ['Todas', 'Completada', 'Cancelada'];
  readonly rango = signal(this.rangos[0]);
  readonly metodoFiltro = signal('Todos');
  readonly estadoFiltro = signal('Todas');
  readonly productoFiltro = signal('Todos');

  readonly metodosFiltro = computed(() => ['Todos', ...this.metodos.map((m) => m.nombre)]);
  readonly productosFiltro = computed(() => ['Todos', ...this.productos.map((p) => p.nombre)]);
  readonly metodosFiltrados = computed(() =>
    this.metodoFiltro() === 'Todos' ? this.metodos : this.metodos.filter((m) => m.nombre === this.metodoFiltro()),
  );
  readonly productosFiltrados = computed(() =>
    this.productoFiltro() === 'Todos'
      ? this.productos
      : this.productos.filter((p) => p.nombre === this.productoFiltro()),
  );
  readonly ventasFiltradas = computed(() => {
    const metodo = this.metodoFiltro();
    const estado = this.estadoFiltro();
    const rango = this.rango();
    const fechas = this.ventas.map((v) => v.fecha);
    return this.ventas.filter(
      (v) =>
        (metodo === 'Todos' || v.metodo === metodo) &&
        (estado === 'Todas' || v.estado === estado) &&
        (rango === 'Todo el periodo' || enUltimos7Dias(v.fecha, fechas)),
    );
  });

  readonly indicadores = [
    { eyebrow: 'VENTAS TOTALES', value: '$184,560.00' },
    { eyebrow: 'TRANSACCIONES', value: '1,284' },
    { eyebrow: 'TICKET PROMEDIO', value: '$143.77' },
    { eyebrow: 'DESCUENTOS', value: '$4,230.00' },
    { eyebrow: 'DEVOLUCIONES', value: '−$6,420.00' },
    { eyebrow: 'CANCELACIONES', value: '−$12,300.00' },
  ];

  readonly metodos = [
    { nombre: 'Efectivo', monto: '$98,300.00', porcentaje: '53.3%' },
    { nombre: 'Tarjeta', monto: '$61,240.00', porcentaje: '33.2%' },
    { nombre: 'Transferencia', monto: '$25,020.00', porcentaje: '13.5%' },
  ];

  readonly productos = [
    { nombre: productoMock('PROD-019').nombre, codigo: 'PROD-019', unidades: 420, ingresos: '$49,300', porcentaje: '26.2%' },
    { nombre: productoMock('PROD-018').nombre, codigo: 'PROD-018', unidades: 310, ingresos: '$39,800', porcentaje: '21.6%' },
    { nombre: 'Pan artesanal · pieza', codigo: 'PROD-031', unidades: 380, ingresos: '$15,200', porcentaje: '8.2%' },
    { nombre: productoMock('PROD-067').nombre, codigo: 'PROD-067', unidades: 150, ingresos: '$12,400', porcentaje: '6.7%' },
    { nombre: 'Taza térmica · acero', codigo: 'PROD-052', unidades: 64, ingresos: '$11,800', porcentaje: '6.4%' },
  ];

  readonly ventas = [
    { codigo: 'VTA-00231', fecha: '31 oct', metodo: 'Efectivo', total: '$580.00', estado: 'Completada' },
    { codigo: 'VTA-00229', fecha: '30 oct', metodo: 'Efectivo', total: '$1,250.00', estado: 'Completada' },
  ];

  limpiar(): void {
    this.rango.set(this.rangos[0]);
    this.metodoFiltro.set('Todos');
    this.estadoFiltro.set('Todas');
    this.productoFiltro.set('Todos');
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

  volver(): void {
    this.router.navigate(['/reportes']);
  }
}
