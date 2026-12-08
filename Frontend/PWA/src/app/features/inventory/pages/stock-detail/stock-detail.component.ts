import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../../../shared/components/molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmPaginationComponent } from '../../../../shared/components/molecules/pagination/sgfidm-pagination.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

interface Movimiento {
  date: string;
  type: string;
  cantidad: string;
  resultante: number;
  User: string;
}

/**
 * INV-02 — Inventario: detail de existencias (Módulo 05), mode Solo.
 * Canon Figma 1045:129726 adaptado: sin branch ni EMP-XXX en el registro.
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
  ],
  selector: 'sgfidm-detail-existencias',
  templateUrl: './stock-detail.component.html',
  styleUrl: './stock-detail.component.scss',
})
export class DetalleExistenciasComponent {
  private readonly router = inject(Router);

  readonly producto = productoMock('PROD-018');
  readonly code = this.producto.code;
  readonly name = this.producto.name;
  readonly barras = this.producto.codeBarras;
  readonly categoria = this.producto.categoria;
  readonly pagina = signal(1);
  readonly info = signal('');

  readonly indicadores = [
    { eyebrow: 'EXISTENCIAS', value: String(this.producto.existencias) },
    { eyebrow: 'STOCK MÍNIMO', value: String(this.producto.minimo) },
    { eyebrow: 'PRECIO DE VENTA', value: '$185.00' },
    { eyebrow: 'COSTO', value: '$92.00' },
    { eyebrow: 'MARGEN BRUTO', value: '50.3%' },
  ];

  readonly movimientos: Movimiento[] = [
    { date: 'Hoy · 11:20', type: 'Salida · Venta', cantidad: '−2', resultante: 18, User: 'Ana Martínez' },
    { date: 'Ayer · 17:05', type: 'Entrada · Compra', cantidad: '+4', resultante: 20, User: 'Ana Martínez' },
    { date: 'Ayer · 15:40', type: 'Salida · Venta', cantidad: '−6', resultante: 16, User: 'Ana Martínez' },
    { date: '08 nov', type: 'Entrada · Compra', cantidad: '+10', resultante: 22, User: 'Ana Martínez' },
    { date: '04 nov', type: 'Salida · Venta', cantidad: '−2', resultante: 12, User: 'Ana Martínez' },
    { date: '31 oct', type: 'Entrada · Inicial', cantidad: '+8', resultante: 14, User: 'Ana Martínez' },
  ];

  verHistorial(): void {
    this.router.navigate(['/inventory/movimientos']);
  }

  registrar(type: 'entrada' | 'salida' | 'ajuste' | 'transferencia'): void {
    this.router.navigate(['/inventory/movimientos/registrar'], {
      queryParams: { type },
    });
  }

  volver(): void {
    this.router.navigate(['/inventory']);
  }

  pendiente(id: string, name: string): void {
    this.info.set(`ToDo ${id}: «${name}» pendiente de implementar.`);
  }
}


