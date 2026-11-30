import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** FIN-05 — Movimientos financieros (modo Solo). */
@Component({
  selector: 'sgfidm-movimientos-financieros',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="movimientos-financieros-page">
      <header>
        <div>
          <h1>Movimientos financieros</h1>
          <p>Ingresos, gastos y ventas del periodo · modo Solo</p>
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
  readonly columns = ['id', 'fecha', 'tipo', 'concepto', 'estado', 'monto'];
  readonly rows: P3Row[] = [
    { id: 'VTA-00231', fecha: '31 oct', tipo: 'Venta', concepto: 'Venta POS: Café de altura', estado: 'Activo', monto: '+$580.00' },
    { id: 'GAS-00048', fecha: '30 oct', tipo: 'Gasto', concepto: 'Compra de leche', estado: 'Activo', monto: '−$384.00' },
    { id: 'ING-00018', fecha: '29 oct', tipo: 'Ingreso', concepto: 'Venta de mobiliario', estado: 'Activo', monto: '+$4,500.00' },
    { id: 'VTA-00228', fecha: '28 oct', tipo: 'Venta', concepto: 'Venta POS: Cold brew', estado: 'Anulado', monto: '$330.00' },
  ];

  ver(id: string): void { this.router.navigate(['/finanzas/movimientos', id]); }
  volver(): void { this.router.navigate(['/finanzas']); }
}
