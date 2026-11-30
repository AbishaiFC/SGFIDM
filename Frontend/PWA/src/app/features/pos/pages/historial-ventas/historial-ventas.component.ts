import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** POS-05 — Historial de ventas (modo Solo). */
@Component({
  selector: 'sgfidm-historial-ventas',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="historial-ventas-page">
      <header>
        <div>
          <h1>Historial de ventas</h1>
          <p>Ventas del día · solo consulta · modo Solo</p>
        </div>
        <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="volver()">
          Volver al POS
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
    .historial-ventas-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
  `,
})
export class HistorialVentasComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'fecha', 'metodo', 'total', 'estado'];
  readonly rows: P3Row[] = [
    { id: 'VTA-1043', fecha: '10:42', metodo: 'Efectivo', total: '$774.00', estado: 'Completada' },
    { id: 'VTA-1042', fecha: '10:15', metodo: 'Tarjeta', total: '$1,250.00', estado: 'Completada' },
    { id: 'VTA-1041', fecha: '09:58', metodo: 'Efectivo', total: '$340.00', estado: 'Completada' },
    { id: 'VTA-1040', fecha: '09:30', metodo: 'Transferencia', total: '$580.00', estado: 'Cancelada' },
  ];

  ver(folio: string): void { this.router.navigate(['/pos/ventas', folio]); }
  volver(): void { this.router.navigate(['/pos']); }
}
