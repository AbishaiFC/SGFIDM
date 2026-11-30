import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** SUC-01 — Listado de sucursales. */
@Component({
  selector: 'sgfidm-sucursales-page',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="sucursales-page">
      <header>
        <div>
          <h1>Sucursales</h1>
          <p>SUC-01 · modo Con sucursales</p>
        </div>
        <div class="sucursales-page__acciones">
          <sgfidm-button type="secondary" size="md" [width]="'150px'" [height]="'44px'" (click)="seleccionar()">
            Seleccionar activa
          </sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'150px'" [height]="'44px'" (click)="registrar()">
            Registrar sucursal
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
    .sucursales-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .sucursales-page__acciones { display: flex; flex-wrap: wrap; gap: 8px; }
  `,
})
export class SucursalesComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'nombre', 'direccion', 'estado'];
  readonly rows: P3Row[] = [
    { id: 'SUC-001', nombre: 'Sucursal Centro', direccion: 'Av. Principal 123', estado: 'Activa' },
    { id: 'SUC-002', nombre: 'Sucursal Norte', direccion: 'Calle Norte 45', estado: 'Activa' },
    { id: 'SUC-003', nombre: 'Sucursal Sur', direccion: 'Blvd. Sur 89', estado: 'Archivada' },
  ];

  ver(id: string): void { this.router.navigate(['/sucursales', id]); }
  registrar(): void { this.router.navigate(['/sucursales/registrar']); }
  seleccionar(): void { this.router.navigate(['/dashboard/select-branch']); }
}
