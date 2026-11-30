import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../../../shared/components/molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmPaginationComponent } from '../../../../shared/components/molecules/pagination/sgfidm-pagination.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  SgfidmTableComponent,
  TableColumn,
  TableRow,
} from '../../../../shared/components/molecules/table/sgfidm-table.component';

interface Movimiento {
  fecha: string;
  tipo: string;
  cantidad: string;
  resultante: number;
  usuario: string;
}

/**
 * INV-02 — Inventario: Detalle de existencias (Módulo 05), modo Solo.
 * Canon Figma 1045:129726 adaptado: sin sucursal ni EMP-XXX en el registro.
 *
 * INV-03/04/05/06/07 movimientos e historial implementados. ToDo: archivado
 * de existencias.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, 
    SgfidmPanelCardComponent,
    SgfidmIndicatorCardComponent,
    SgfidmPaginationComponent,
    SgfidmButtonComponent,
    SgfidmTableComponent,
  ],
  selector: 'sgfidm-detalle-existencias',
  templateUrl: './detalle-existencias.component.html',
  styleUrl: './detalle-existencias.component.scss',
})
export class DetalleExistenciasComponent {
  private readonly router = inject(Router);

  readonly producto = productoMock('PROD-018');
  readonly codigo = this.producto.codigo;
  readonly nombre = this.producto.nombre;
  readonly barras = this.producto.codigoBarras;
  readonly categoria = this.producto.categoria;
  readonly pagina = signal(1);
  readonly aviso = signal('');

  readonly indicadores = [
    { eyebrow: 'EXISTENCIAS', value: String(this.producto.existencias) },
    { eyebrow: 'STOCK MÍNIMO', value: String(this.producto.minimo) },
    { eyebrow: 'PRECIO DE VENTA', value: '$185.00' },
    { eyebrow: 'COSTO', value: '$92.00' },
    { eyebrow: 'MARGEN BRUTO', value: '50.3%' },
  ];

  readonly columnasTabla: TableColumn[] = [
    { key: 'fecha', header: 'Fecha' },
    { key: 'tipo', header: 'Tipo / motivo' },
    { key: 'cantidad', header: 'Cantidad' },
    { key: 'resultante', header: 'Resultante' },
    { key: 'usuario', header: 'Registrado por' },
  ];

  get filasTabla(): TableRow[] {
    return this.movimientos as unknown as TableRow[];
  }

  readonly movimientos: Movimiento[] = [
    { fecha: 'Hoy · 11:20', tipo: 'Salida · Venta', cantidad: '−2', resultante: 18, usuario: 'Ana Martínez' },
    { fecha: 'Ayer · 17:05', tipo: 'Entrada · Compra', cantidad: '+4', resultante: 20, usuario: 'Ana Martínez' },
    { fecha: 'Ayer · 15:40', tipo: 'Salida · Venta', cantidad: '−6', resultante: 16, usuario: 'Ana Martínez' },
    { fecha: '08 nov', tipo: 'Entrada · Compra', cantidad: '+10', resultante: 22, usuario: 'Ana Martínez' },
    { fecha: '04 nov', tipo: 'Salida · Venta', cantidad: '−2', resultante: 12, usuario: 'Ana Martínez' },
    { fecha: '31 oct', tipo: 'Entrada · Inicial', cantidad: '+8', resultante: 14, usuario: 'Ana Martínez' },
  ];

  verHistorial(): void {
    this.router.navigate(['/inventario/movimientos']);
  }

  registrar(tipo: 'entrada' | 'salida' | 'ajuste' | 'transferencia'): void {
    this.router.navigate(['/inventario/movimientos/registrar'], {
      queryParams: { tipo },
    });
  }

  volver(): void {
    this.router.navigate(['/inventario']);
  }

  pendiente(id: string, nombre: string): void {
    this.aviso.set(`ToDo ${id}: «${nombre}» pendiente de implementar.`);
  }
}
