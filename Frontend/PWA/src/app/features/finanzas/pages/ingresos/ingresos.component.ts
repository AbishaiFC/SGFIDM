import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** FIN-02 — Listado de ingresos (modo Solo). */
@Component({
  selector: 'sgfidm-ingresos',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="ingresos-page">
      <header>
        <div>
          <h1>Ingresos</h1>
          <p>Ventas e ingresos manuales del periodo · modo Solo</p>
        </div>
        <sgfidm-button type="primary" size="md" [width]="'180px'" [height]="'44px'" (click)="registrar()">
          Registrar ingreso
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
      @if (aviso()) { <p role="status">{{ aviso() }}</p> }
    </div>
  `,
  styles: `
    .ingresos-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
  `,
})
export class IngresosComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'concepto', 'monto', 'origen', 'fecha'];
  readonly rows: P3Row[] = [
    { id: 'ING-00018', concepto: 'Venta de mobiliario en desuso', monto: '+$4,500.00', origen: 'Manual', fecha: '29 oct' },
    { id: 'ING-00017', concepto: 'Préstamo recibido', monto: '+$3,000.00', origen: 'Manual', fecha: '22 oct' },
    { id: 'VTA-00231', concepto: 'Venta POS', monto: '+$580.00', origen: 'POS', fecha: '31 oct' },
  ];
  readonly aviso = signal('');

  registrar(): void { this.router.navigate(['/finanzas/ingresos/registrar']); }
  ver(id: string): void { this.router.navigate(['/finanzas/movimientos', id]); }
}
