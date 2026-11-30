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
 * REP-03 — Reportes: Inventario (Módulo 10), modo Solo. Canon Figma 1045:141301.
 * Inventario global del negocio (sin comparativo entre sucursales). Solo consulta.
 *
 * REP-04/05 y REP-06/07 implementados; quedan los vínculos a INV-09/12 (existencias
 * por sucursal, requiere backend).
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
  templateUrl: './reporte-inventario.component.html',
  styleUrl: './reporte-inventario.component.scss',
})
export class ReporteInventarioComponent {
  private readonly router = inject(Router);

  readonly aviso = signal('');
  readonly exportando = signal(false);

  readonly rangos = ['Todo el periodo', 'Últimos 7 días'];
  readonly estados = ['Todos', 'Normal', 'Bajo stock', 'Agotado'];
  readonly tipos = ['Todos', 'Entrada', 'Salida'];
  readonly rango = signal(this.rangos[0]);
  readonly productoFiltro = signal('Todos');
  readonly categoriaFiltro = signal('Todas');
  readonly tipoFiltro = signal('Todos');
  readonly estadoFiltro = signal('Todos');

  readonly productosFiltro = computed(() => ['Todos', ...this.productos.map((p) => p.nombre)]);
  readonly categoriasFiltro = computed(() => ['Todas', ...new Set(this.productos.map((p) => p.categoria))]);
  readonly productosFiltrados = computed(() => {
    const producto = this.productoFiltro();
    const categoria = this.categoriaFiltro();
    const estado = this.estadoFiltro();
    return this.productos.filter(
      (p) =>
        (producto === 'Todos' || p.nombre === producto) &&
        (categoria === 'Todas' || p.categoria === categoria) &&
        (estado === 'Todos' || p.estado === estado),
    );
  });
  readonly movimientosFiltrados = computed(() => {
    const tipo = this.tipoFiltro();
    const rango = this.rango();
    const fechas = this.movimientos.map((m) => m.fecha);
    return this.movimientos.filter(
      (m) =>
        (tipo === 'Todos' || m.tipo === tipo) &&
        (rango === 'Todo el periodo' || enUltimos7Dias(m.fecha, fechas)),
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
    { nombre: productoMock('PROD-019').nombre, codigo: 'PROD-019', categoria: productoMock('PROD-019').categoria, disponibles: productoMock('PROD-019').existencias, minimo: productoMock('PROD-019').minimo, estado: 'Bajo stock' },
    { nombre: productoMock('PROD-018').nombre, codigo: 'PROD-018', categoria: productoMock('PROD-018').categoria, disponibles: productoMock('PROD-018').existencias, minimo: productoMock('PROD-018').minimo, estado: 'Normal' },
    { nombre: productoMock('PROD-031').nombre, codigo: 'PROD-031', categoria: productoMock('PROD-031').categoria, disponibles: productoMock('PROD-031').existencias, minimo: productoMock('PROD-031').minimo, estado: 'Bajo stock' },
    { nombre: productoMock('PROD-067').nombre, codigo: 'PROD-067', categoria: productoMock('PROD-067').categoria, disponibles: productoMock('PROD-067').existencias, minimo: productoMock('PROD-067').minimo, estado: 'Agotado' },
    { nombre: 'Té verde en hoja', codigo: 'PROD-073', categoria: 'Café y té', disponibles: 24, minimo: 4, estado: 'Normal' },
  ];

  readonly movimientos = [
    { codigo: 'MOV-0343', fecha: '31 oct', tipo: 'Salida', motivo: 'Venta POS · Café de altura', cantidad: '-2' },
    { codigo: 'MOV-0342', fecha: '30 oct', tipo: 'Salida', motivo: 'Venta POS · Pan artesanal', cantidad: '-20' },
    { codigo: 'MOV-0339', fecha: '24 oct', tipo: 'Entrada', motivo: 'Compra · Grano de café', cantidad: '+50' },
  ];

  readonly alertas = [
    { tipo: 'Agotado', texto: 'Cold brew 1 L (PROD-067)' },
    { tipo: 'Agotado', texto: 'Pan artesanal (PROD-031)' },
    { tipo: 'Bajo stock', texto: 'Grano de café (PROD-019)' },
    { tipo: 'Bajo stock', texto: 'Té verde (PROD-073)' },
  ];

  limpiar(): void {
    this.rango.set(this.rangos[0]);
    this.productoFiltro.set('Todos');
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

  volver(): void {
    this.router.navigate(['/reportes']);
  }
}
