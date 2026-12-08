import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/patterns/p3-admin-table/sgfidm-p3-admin-table.component';

/** SUC-01 — Listado de branches. */
@Component({
  selector: 'sgfidm-branches-page',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="branches-page">
      <header>
        <div>
          <h1>branches</h1>
          <p>SUC-01 · mode Con branches</p>
        </div>
        <div class="branches-page__actions">
          <sgfidm-button type="secondary" size="md" [width]="'150px'" [height]="'44px'" (click)="seleccionar()">
            Seleccionar activa
          </sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'150px'" [height]="'44px'" (click)="registrar()">
            Registrar branch
          </sgfidm-button>
        </div>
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
    .branches-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .branches-page__actions { display: flex; flex-wrap: wrap; gap: 8px; }
  `,
})
export class branchesComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'name', 'direction', 'status'];
  readonly rows: P3Row[] = [
    { id: 'SUC-001', name: 'branch Centro', direction: 'Av. Principal 123', status: 'Activa' },
    { id: 'SUC-002', name: 'branch Norte', direction: 'Calle Norte 45', status: 'Activa' },
    { id: 'SUC-003', name: 'branch Sur', direction: 'Blvd. Sur 89', status: 'Archivada' },
  ];

  ver(id: string): void { this.router.navigate(['/branches', id]); }
  registrar(): void { this.router.navigate(['/branches/registrar']); }
  seleccionar(): void { this.router.navigate(['/dashboard/select-branch']); }
}


