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
 * REP-03 — Reportes: Inventario (Módulo 10), mode Solo. Canon Figma 1045:141301.
 * Inventario global del business (sin comparativo entre branches). Solo consulta.
 *
 * REP-04/05 y REP-06/07 implementados; quedan los vínculos a INV-09/12 (existencias
 * por branch, requiere backend).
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
  selector: 'sgfidm-reporte-inventario',
  templateUrl: './inventory-report.component.html',
  styleUrl: './inventory-report.component.scss',
})
export class ReporteInventarioComponent {
  private readonly router = inject(Router);

  readonly info = signal('');
  readonly exportando = signal(false);

  readonly rangos = ['Todo el periodo', 'Últimos 7 días'];
  readonly estados = ['Todos', 'Normal', 'Bajo stock', 'Agotado'];
  readonly types = ['Todos', 'Entrada', 'Salida'];
  readonly rango = signal(this.rangos[0]);
  readonly productofilter = signal('Todos');
  readonly categoriafilter = signal('Todas');
  readonly typefilter = signal('Todos');
  readonly estadofilter = signal('Todos');

  readonly productosfilter = computed(() => ['Todos', ...this.productos.map((p) => p.name)]);
  readonly categoriasfilter = computed(() => ['Todas', ...new Set(this.productos.map((p) => p.categoria))]);
  readonly productosFiltrados = computed(() => {
    const producto = this.productofilter();
    const categoria = this.categoriafilter();
    const status = this.estadofilter();
    return this.productos.filter(
      (p) =>
        (producto === 'Todos' || p.name === producto) &&
        (categoria === 'Todas' || p.categoria === categoria) &&
        (status === 'Todos' || p.status === status),
    );
  });
  readonly movimientosFiltrados = computed(() => {
    const type = this.typefilter();
    const rango = this.rango();
    const fechas = this.movimientos.map((m) => m.date);
    return this.movimientos.filter(
      (m) =>
        (type === 'Todos' || m.type === type) &&
        (rango === 'Todo el periodo' || enUltimos7Dias(m.date, fechas)),
    );
  });

  readonly indicadores = [
    { eyebrow: 'EXISTENCIAS', value: '1,240 uds' },
    { eyebrow: 'VALOR INVENTARIO', value: '$186,400.00' },
    { eyebrow: 'BAJO STOCK', value: '14' },
    { eyebrow: 'AGOTADOS', value: '3' },
    { eyebrow: 'MOVIMIENTOS', value: '327' },
    { eyebrow: 'SIN COSTO', value: '2 productos' },
  ];

  readonly productos = [
    { name: productoMock('PROD-019').name, code: 'PROD-019', categoria: productoMock('PROD-019').categoria, disponibles: productoMock('PROD-019').existencias, minimo: productoMock('PROD-019').minimo, status: 'Bajo stock' },
    { name: productoMock('PROD-018').name, code: 'PROD-018', categoria: productoMock('PROD-018').categoria, disponibles: productoMock('PROD-018').existencias, minimo: productoMock('PROD-018').minimo, status: 'Normal' },
    { name: productoMock('PROD-031').name, code: 'PROD-031', categoria: productoMock('PROD-031').categoria, disponibles: productoMock('PROD-031').existencias, minimo: productoMock('PROD-031').minimo, status: 'Bajo stock' },
    { name: productoMock('PROD-067').name, code: 'PROD-067', categoria: productoMock('PROD-067').categoria, disponibles: productoMock('PROD-067').existencias, minimo: productoMock('PROD-067').minimo, status: 'Agotado' },
    { name: 'Té verde en hoja', code: 'PROD-073', categoria: 'Café y té', disponibles: 24, minimo: 4, status: 'Normal' },
  ];

  readonly movimientos = [
    { code: 'MOV-0343', date: '31 oct', type: 'Salida', motivo: 'Venta POS · Café de altura', cantidad: '-2' },
    { code: 'MOV-0342', date: '30 oct', type: 'Salida', motivo: 'Venta POS · Pan artesanal', cantidad: '-20' },
    { code: 'MOV-0339', date: '24 oct', type: 'Entrada', motivo: 'Compra · Grano de café', cantidad: '+50' },
  ];

  readonly alerts = [
    { type: 'Agotado', texto: 'Cold brew 1 L (PROD-067)' },
    { type: 'Agotado', texto: 'Pan artesanal (PROD-031)' },
    { type: 'Bajo stock', texto: 'Grano de café (PROD-019)' },
    { type: 'Bajo stock', texto: 'Té verde (PROD-073)' },
  ];

  limpiar(): void {
    this.rango.set(this.rangos[0]);
    this.productofilter.set('Todos');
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

  volver(): void {
    this.router.navigate(['/reports']);
  }
}


