import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** EMP-01 — Listado de empleados. */
@Component({
  selector: 'sgfidm-empleados-page',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="empleados-page">
      <header>
        <div>
          <h1>Empleados</h1>
          <p>EMP-01 · gestión de cuentas y roles · modo Con empleados</p>
        </div>
        <div class="empleados-page__acciones">
          <sgfidm-button type="secondary" size="md" [width]="'150px'" [height]="'44px'" (click)="roles()">
            Roles y permisos
          </sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'160px'" [height]="'44px'" (click)="registrar()">
            Registrar empleado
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
    .empleados-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .empleados-page__acciones { display: flex; flex-wrap: wrap; gap: 8px; }
  `,
})
export class EmpleadosComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'nombre', 'rol', 'sucursal', 'estado'];
  readonly rows: P3Row[] = [
    { id: 'EMP-003', nombre: 'Carlos Mendoza', rol: 'Cajero', sucursal: 'SUC-001', estado: 'Activo' },
    { id: 'EMP-004', nombre: 'Luis Ruiz', rol: 'Almacenista', sucursal: 'SUC-001', estado: 'Activo' },
    { id: 'EMP-005', nombre: 'Marta Soto', rol: 'Supervisor', sucursal: 'SUC-001', estado: 'Invitación' },
    { id: 'EMP-007', nombre: 'Ana Torres', rol: 'Cajero', sucursal: 'SUC-001', estado: 'Bloqueado' },
  ];

  ver(id: string): void { this.router.navigate(['/empleados', id]); }
  registrar(): void { this.router.navigate(['/empleados/registrar']); }
  roles(): void { this.router.navigate(['/empleados/roles']); }
}
