import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import {
  P3Row,
  SgfidmP3TablaAdministrativaComponent,
} from '../../../../shared/components/organisms/patterns/p3-tabla-administrativa/sgfidm-p3-tabla-administrativa.component';

/** CONF-05 — Auditoría de operaciones sensibles (modo Solo). */
@Component({
  selector: 'sgfidm-auditoria-config',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmP3TablaAdministrativaComponent],
  template: `
    <div class="config-subview">
      <header>
        <div>
          <h1>Auditoría</h1>
          <p>CONF-05 · permiso audit.view · modo Solo</p>
        </div>
        <sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button>
      </header>
      <sgfidm-panel-card>
        <sgfidm-p3-tabla-administrativa [columns]="columns" [rows]="rows" [pageSize]="5" />
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .config-subview { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
  `,
})
export class AuditoriaConfigComponent {
  private readonly router = inject(Router);
  readonly columns = ['id', 'fecha', 'accion', 'autor', 'resultado'];
  readonly rows: P3Row[] = [
    { id: 'AUD-014', fecha: '10 nov 10:44', accion: 'Cierre de caja', autor: 'Ana Martínez', resultado: 'OK' },
    { id: 'AUD-013', fecha: '09 nov 18:02', accion: 'Archivar producto', autor: 'Ana Martínez', resultado: 'OK' },
    { id: 'AUD-012', fecha: '09 nov 17:55', accion: 'Cambio de PIN', autor: 'Ana Martínez', resultado: 'OK' },
    { id: 'AUD-011', fecha: '08 nov 09:12', accion: 'Apertura de caja', autor: 'Ana Martínez', resultado: 'OK' },
  ];

  volver(): void { this.router.navigate(['/dashboard/configuracion']); }
}
