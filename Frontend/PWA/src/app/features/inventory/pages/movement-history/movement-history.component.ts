import { Component, computed, inject, signal } from '@angular/core';
import { etiquetaProductoMock } from '../../../../core/services/data/mock/catalogo.fixture';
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
} from '../../../reports/pages/exportar-modal/exportar.utils';

interface Movimiento {
  date: string;
  code: string;
  type: string;
  producto: string;
  cantidad: string;
  notas: string;
}

/**
 * INV-04 — Inventario: Historial de movimientos (Módulo 05), mode Solo.
 * Canon Figma 1045:131543. Registros inmutables, orden descendente.
 *
 * REP-07 reutiliza el generador CSV/XLS compartido con los reports. ToDo:
 * filters por employee/branch de otros modos.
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
  ],
  selector: 'sgfidm-historial-movimientos',
  templateUrl: './movement-history.component.html',
  styleUrl: './movement-history.component.scss',
})
export class HistorialMovimientosComponent {
  private readonly router = inject(Router);

  readonly busqueda = signal('');
  readonly type = signal('Todos los types');
  readonly periodo = signal('Últimos 30 días');
  readonly pagina = signal(1);
  readonly info = signal('');

  readonly types = ['Todos los types', 'Entrada', 'Salida', 'Ajuste'];
  readonly periodos = ['Últimos 30 días', 'Últimos 7 días', 'Todo el periodo'];

  readonly movimientos: Movimiento[] = [
    { date: '09 nov · 11:20', code: 'MOV-381', type: 'Entrada · Compra', producto: etiquetaProductoMock('PROD-018'), cantidad: '+6 / 18', notas: 'Factura 0081' },
    { date: '09 nov · 10:12', code: 'MOV-380', type: 'Salida · Venta', producto: etiquetaProductoMock('PROD-018'), cantidad: '−2 / 17', notas: 'POS-081' },
    { date: '08 nov · 16:02', code: 'MOV-378', type: 'Salida · Venta', producto: etiquetaProductoMock('PROD-019'), cantidad: '−1 / 3', notas: 'POS-081' },
    { date: '08 nov · 12:42', code: 'MOV-377', type: 'Ajuste · Conteo', producto: etiquetaProductoMock('PROD-019'), cantidad: '±1 / 3', notas: 'Conteo físico' },
    { date: '07 nov · 09:30', code: 'MOV-374', type: 'Entrada · Inventario inicial', producto: etiquetaProductoMock('PROD-022'), cantidad: '+4 / 9', notas: 'Apertura de inventario' },
    { date: '07 nov · 08:15', code: 'MOV-373', type: 'Entrada · Devolución', producto: etiquetaProductoMock('PROD-022'), cantidad: '+1 / 5', notas: 'Devolución de cliente' },
  ];

  readonly filtrados = computed(() => {
    const q = this.busqueda().trim().toLowerCase();
    const type = this.type();
    return this.movimientos.filter((m) => {
      const texto =
        !q ||
        m.code.toLowerCase().includes(q) ||
        m.producto.toLowerCase().includes(q) ||
        m.notas.toLowerCase().includes(q);
      const portype = type === 'Todos los types' || m.type.startsWith(type);
      return texto && portype;
    });
  });

  registrar(): void {
    this.router.navigate(['/inventory/movimientos/registrar']);
  }

  exportar(): void {
    const solicitud = {
      reporte: 'Historial de movimientos',
      formato: 'CSV',
      separador: 'Coma',
      incluirTotales: 'Sí',
      detail: `INV-04 · ${this.filtrados().length} movimientos filtrados`,
      filas: this.filtrados().length,
    };
    descargarExportacion(solicitud);
    registrarExportacion(solicitud);
    this.info.set(
      `REP-07: exportación de ${solicitud.filas} movimientos descargada y registrada en REP-06.`,
    );
  }
}


