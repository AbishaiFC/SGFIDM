import { Component, computed, inject, signal } from '@angular/core';
import { etiquetaProductoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import {
  SgfidmTableComponent,
  TableColumn,
  TableRow,
} from '../../../../shared/components/molecules/table/sgfidm-table.component';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmSearchBarComponent } from '../../../../shared/components/molecules/search-bar/sgfidm-search-bar.component';
import { SgfidmPaginationComponent } from '../../../../shared/components/molecules/pagination/sgfidm-pagination.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import {
  descargarExportacion,
  registrarExportacion,
} from '../../../reportes/pages/exportar-modal/exportar.utils';

interface Movimiento {
  fecha: string;
  codigo: string;
  tipo: string;
  producto: string;
  cantidad: string;
  notas: string;
}

/**
 * INV-04 — Inventario: Historial de movimientos (Módulo 05), modo Solo.
 * Canon Figma 1045:131543. Registros inmutables, orden descendente.
 *
 * REP-07 reutiliza el generador CSV/XLS compartido con los reportes. ToDo:
 * filtros por empleado/sucursal de otros modos.
 */
@Component({
  standalone: true,
  imports: [
    FormsModule,
    SgfidmPanelCardComponent,
    SgfidmSearchBarComponent,
    SgfidmPaginationComponent,
    SgfidmButtonComponent,
    SgfidmSelectComponent,
    SgfidmTableComponent,
  ],
  selector: 'sgfidm-historial-movimientos',
  templateUrl: './historial-movimientos.component.html',
  styleUrl: './historial-movimientos.component.scss',
})
export class HistorialMovimientosComponent {
  private readonly router = inject(Router);

  readonly busqueda = signal('');
  readonly tipo = signal('Todos los tipos');
  readonly periodo = signal('Últimos 30 días');
  readonly pagina = signal(1);
  readonly aviso = signal('');

  readonly tipos = ['Todos los tipos', 'Entrada', 'Salida', 'Ajuste'];
  readonly periodos = ['Últimos 30 días', 'Últimos 7 días', 'Todo el periodo'];

  readonly movimientos: Movimiento[] = [
    { fecha: '09 nov · 11:20', codigo: 'MOV-381', tipo: 'Entrada · Compra', producto: etiquetaProductoMock('PROD-018'), cantidad: '+6 / 18', notas: 'Factura 0081' },
    { fecha: '09 nov · 10:12', codigo: 'MOV-380', tipo: 'Salida · Venta', producto: etiquetaProductoMock('PROD-018'), cantidad: '−2 / 17', notas: 'POS-081' },
    { fecha: '08 nov · 16:02', codigo: 'MOV-378', tipo: 'Salida · Venta', producto: etiquetaProductoMock('PROD-019'), cantidad: '−1 / 3', notas: 'POS-081' },
    { fecha: '08 nov · 12:42', codigo: 'MOV-377', tipo: 'Ajuste · Conteo', producto: etiquetaProductoMock('PROD-019'), cantidad: '±1 / 3', notas: 'Conteo físico' },
    { fecha: '07 nov · 09:30', codigo: 'MOV-374', tipo: 'Entrada · Inventario inicial', producto: etiquetaProductoMock('PROD-022'), cantidad: '+4 / 9', notas: 'Apertura de inventario' },
    { fecha: '07 nov · 08:15', codigo: 'MOV-373', tipo: 'Entrada · Devolución', producto: etiquetaProductoMock('PROD-022'), cantidad: '+1 / 5', notas: 'Devolución de cliente' },
  ];

  readonly columnasTabla: TableColumn[] = [
    { key: 'fecha', header: 'Fecha' },
    { key: 'codigo', header: 'Código' },
    { key: 'tipo', header: 'Tipo / motivo' },
    { key: 'producto', header: 'Producto' },
    { key: 'cantidad', header: 'Cant. / stock' },
    { key: 'notas', header: 'Notas' },
  ];

  get filasTabla(): TableRow[] {
    return this.filtrados() as unknown as TableRow[];
  }

  readonly filtrados = computed(() => {
    const q = this.busqueda().trim().toLowerCase();
    const tipo = this.tipo();
    return this.movimientos.filter((m) => {
      const texto =
        !q ||
        m.codigo.toLowerCase().includes(q) ||
        m.producto.toLowerCase().includes(q) ||
        m.notas.toLowerCase().includes(q);
      const porTipo = tipo === 'Todos los tipos' || m.tipo.startsWith(tipo);
      return texto && porTipo;
    });
  });

  registrar(): void {
    this.router.navigate(['/inventario/movimientos/registrar']);
  }

  exportar(): void {
    const solicitud = {
      reporte: 'Historial de movimientos',
      formato: 'CSV',
      separador: 'Coma',
      incluirTotales: 'Sí',
      detalle: `INV-04 · ${this.filtrados().length} movimientos filtrados`,
      filas: this.filtrados().length,
    };
    descargarExportacion(solicitud);
    registrarExportacion(solicitud);
    this.aviso.set(
      `REP-07: exportación de ${solicitud.filas} movimientos descargada y registrada en REP-06.`,
    );
  }
}
