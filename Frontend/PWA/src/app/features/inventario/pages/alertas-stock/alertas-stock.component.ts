import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmIconButtonComponent } from '../../../../shared/components/atoms/icon-button/sgfidm-icon-button.component';
import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmChipComponent } from '../../../../shared/components/atoms/chip/sgfidm-chip.component';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';

/**
 * INV-08 — Inventario: Alertas de stock (Módulo 05), modo Solo.
 * Canon Figma 1045:129243. Sin sucursal: alertas globales del negocio.
 *
 * INV-05 ajustes e INV-06/07 transferencias implementados en registrar-movimiento.
 * ToDo: filtros por rol de otros modos.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmIconButtonComponent, SgfidmPanelCardComponent, SgfidmChipComponent],
  selector: 'sgfidm-alertas-stock',
  templateUrl: './alertas-stock.component.html',
  styleUrl: './alertas-stock.component.scss',
})
export class AlertasStockComponent {
  private readonly router = inject(Router);

  readonly vista = signal<'Agotados' | 'Bajo stock'>('Agotados');

  readonly agotados = [
    { nombre: productoMock('PROD-022').nombre, codigo: 'PROD-022', minimo: productoMock('PROD-022').minimo, entrada: '06 nov · +8' },
    { nombre: 'Filtro de agua', codigo: 'PROD-043', minimo: 4, entrada: '05 nov · +6' },
  ];

  readonly bajoStock = [
    { nombre: productoMock('PROD-019').nombre, codigo: 'PROD-019', actual: productoMock('PROD-019').existencias, minimo: productoMock('PROD-019').minimo, deficit: productoMock('PROD-019').minimo - productoMock('PROD-019').existencias },
    { nombre: 'Leche entera', codigo: 'PROD-041', actual: 2, minimo: 6, deficit: 4 },
  ];

  abrir(codigo: string): void {
    this.router.navigate(['/inventario', codigo]);
  }
}
