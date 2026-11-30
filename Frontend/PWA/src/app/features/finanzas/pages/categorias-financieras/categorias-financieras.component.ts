import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** FIN-04 — Categorías financieras (modo Solo). */
@Component({
  selector: 'sgfidm-categorias-financieras',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="categorias-financieras-page">
      <header>
        <div>
          <h1>Categorías financieras</h1>
          <p>Agrupa ingresos y gastos por concepto</p>
        </div>
        <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="volver()">
          Volver
        </sgfidm-button>
      </header>
      <sgfidm-panel-card>
        <sgfidm-p3-tabla-administrativa
          [columns]="columns"
          [rows]="rows"
          [pageSize]="10"
        />
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .categorias-financieras-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
  `,
})
export class CategoriasFinancierasComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'nombre', 'tipo', 'monto'];
  readonly rows: P3Row[] = [
    { id: 'CATF-001', nombre: 'Insumos y materia prima', tipo: 'Gasto', monto: '$14,800.00' },
    { id: 'CATF-002', nombre: 'Servicios básicos', tipo: 'Gasto', monto: '$8,200.00' },
    { id: 'CATF-003', nombre: 'Mantenimiento', tipo: 'Gasto', monto: '$5,600.00' },
    { id: 'CATI-001', nombre: 'Ventas', tipo: 'Ingreso', monto: '$118,450.00' },
    { id: 'CATI-002', nombre: 'Ingresos manuales', tipo: 'Ingreso', monto: '$10,000.00' },
  ];

  volver(): void { this.router.navigate(['/finanzas']); }
}
