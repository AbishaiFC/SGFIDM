import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** FIN-03 — Listado de gastos (modo Solo). */
@Component({
  selector: 'sgfidm-gastos',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="gastos-page">
      <header>
        <div>
          <h1>Gastos</h1>
          <p>Registros del periodo · modo Solo</p>
        </div>
        <sgfidm-button type="primary" size="md" [width]="'180px'" [height]="'44px'" (click)="registrar()">
          Registrar gasto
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

      @if (aviso()) {
        <p class="gastos-page__aviso" role="status">{{ aviso() }}</p>
      }
    </div>
  `,
  styles: `
    .gastos-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .gastos-page__aviso { font-size: 11px; color: var(--sgfidm-color-text-secondary); }
  `,
})
export class GastosComponent {
  private readonly router = inject(Router);

  readonly columns = ['id', 'concepto', 'monto', 'metodo', 'fecha'];
  readonly rows: P3Row[] = [
    { id: 'GAS-00049', concepto: 'Compra de insumos', monto: '−$650.00', metodo: 'Efectivo', fecha: '05 nov' },
    { id: 'GAS-00048', concepto: 'Leche entera y deslactosada', monto: '−$384.00', metodo: 'Efectivo', fecha: '30 oct' },
    { id: 'GAS-00047', concepto: 'Internet fibra óptica', monto: '−$899.00', metodo: 'Tarjeta', fecha: '28 oct' },
    { id: 'GAS-00046', concepto: 'Mantenimiento de báscula', monto: '−$1,200.00', metodo: 'Transferencia', fecha: '24 oct' },
    { id: 'GAS-00045', concepto: 'Empaques y bolsas', monto: '−$340.00', metodo: 'Efectivo', fecha: '20 oct' },
    { id: 'GAS-00044', concepto: 'Servicio de limpieza', monto: '−$780.00', metodo: 'Tarjeta', fecha: '18 oct' },
  ];
  readonly aviso = signal('');

  registrar(): void {
    this.router.navigate(['/finanzas/gastos/registrar']);
  }

  ver(id: string): void {
    this.aviso.set(`Detalle de ${id} pendiente de implementar (FIN-09).`);
  }
}
