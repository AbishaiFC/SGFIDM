import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/patterns/p3-admin-table/sgfidm-p3-admin-table.component';

/** EMP-01 — Listado de employees. */
@Component({
  selector: 'sgfidm-employees-page',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="employees-page">
      <header>
        <div>
          <h1>Empleados</h1>
          <p>EMP-01 · gestión de cuentas y roles · mode Con employees</p>
        </div>
        <div class="employees-page__actions">
          <sgfidm-button type="secondary" size="md" [width]="'150px'" [height]="'44px'" (click)="roles()">
            Roles y permisos
          </sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'160px'" [height]="'44px'" (click)="registrar()">
            Registrar employee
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
    .employees-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .employees-page__actions { display: flex; flex-wrap: wrap; gap: 8px; }
  `,
})
export class EmpleadosComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'name', 'rol', 'branch', 'status'];
  readonly rows: P3Row[] = [
    { id: 'EMP-003', name: 'Carlos Mendoza', rol: 'Cajero', branch: 'SUC-001', status: 'Activo' },
    { id: 'EMP-004', name: 'Luis Ruiz', rol: 'Almacenista', branch: 'SUC-001', status: 'Activo' },
    { id: 'EMP-005', name: 'Marta Soto', rol: 'Supervisor', branch: 'SUC-001', status: 'Invitación' },
    { id: 'EMP-007', name: 'Ana Torres', rol: 'Cajero', branch: 'SUC-001', status: 'Bloqueado' },
  ];

  ver(id: string): void { this.router.navigate(['/employees', id]); }
  registrar(): void { this.router.navigate(['/employees/registrar']); }
  roles(): void { this.router.navigate(['/employees/roles']); }
}


