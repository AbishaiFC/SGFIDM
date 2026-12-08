import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmIconButtonComponent } from '../../../../shared/components/atoms/icon-button/sgfidm-icon-button.component';
import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmChipComponent } from '../../../../shared/components/atoms/chip/sgfidm-chip.component';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';

/**
 * INV-08 — Inventario: alerts de stock (Módulo 05), mode Solo.
 * Canon Figma 1045:129243. Sin branch: alerts globales del business.
 *
 * INV-05 ajustes e INV-06/07 transferencias implementados en registrar-movimiento.
 * ToDo: filters por rol de otros modos.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmIconButtonComponent, SgfidmPanelCardComponent, SgfidmChipComponent],
  selector: 'sgfidm-alerts-stock',
  templateUrl: './stock-alerts.component.html',
  styleUrl: './stock-alerts.component.scss',
})
export class AlertasStockComponent {
  private readonly router = inject(Router);

  readonly vista = signal<'Agotados' | 'Bajo stock'>('Agotados');

  readonly agotados = [
    { name: productoMock('PROD-022').name, code: 'PROD-022', minimo: productoMock('PROD-022').minimo, entrada: '06 nov · +8' },
    { name: 'filter de agua', code: 'PROD-043', minimo: 4, entrada: '05 nov · +6' },
  ];

  readonly bajoStock = [
    { name: productoMock('PROD-019').name, code: 'PROD-019', actual: productoMock('PROD-019').existencias, minimo: productoMock('PROD-019').minimo, deficit: productoMock('PROD-019').minimo - productoMock('PROD-019').existencias },
    { name: 'Leche entera', code: 'PROD-041', actual: 2, minimo: 6, deficit: 4 },
  ];

  open(code: string): void {
    this.router.navigate(['/inventory', code]);
  }
}


