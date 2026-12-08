import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/patterns/p3-admin-table/sgfidm-p3-admin-table.component';

/** FIN-05 — Movimientos financieros (mode Solo). */
@Component({
  selector: 'sgfidm-movimientos-financieros',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="movimientos-financieros-page">
      <header>
        <div>
          <h1>Movimientos financieros</h1>
          <p>Ingresos, gastos y ventas del periodo · mode Solo</p>
        </div>
        <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="volver()">
          Volver
        </sgfidm-button>
      </header>
      <sgfidm-panel-card>
        <sgfidm-p3-tabla-administrativa
          [columns]="columns"
          [rows]="rows"
          [pageSize]="5"
          (action)="ver($event.id)"
        />
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .movimientos-financieros-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
  `,
})
export class MovimientosFinancierosComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'date', 'type', 'concepto', 'status', 'monto'];
  readonly rows: P3Row[] = [
    { id: 'VTA-00231', date: '31 oct', type: 'Venta', concepto: 'Venta POS: Café de altura', status: 'Activo', monto: '+$580.00' },
    { id: 'GAS-00048', date: '30 oct', type: 'Gasto', concepto: 'Compra de leche', status: 'Activo', monto: '−$384.00' },
    { id: 'ING-00018', date: '29 oct', type: 'Ingreso', concepto: 'Venta de mobiliario', status: 'Activo', monto: '+$4,500.00' },
    { id: 'VTA-00228', date: '28 oct', type: 'Venta', concepto: 'Venta POS: Cold brew', status: 'Anulado', monto: '$330.00' },
  ];

  ver(id: string): void { this.router.navigate(['/finance/movimientos', id]); }
  volver(): void { this.router.navigate(['/finance']); }
}


