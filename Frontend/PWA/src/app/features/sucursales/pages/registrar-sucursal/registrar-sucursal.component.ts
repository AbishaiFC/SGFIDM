import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** SUC-02 — Registrar sucursal. */
@Component({
  selector: 'sgfidm-registrar-sucursal',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmButtonComponent],
  template: `
    <div class="sucursal-form">
      <header>
        <h1>Registrar sucursal</h1>
        <p>SUC-02 · modo Con sucursales</p>
      </header>
      <sgfidm-panel-card>
        <div class="sucursal-form__grid">
          <sgfidm-form-field label="Nombre" [(value)]="nombre" />
          <sgfidm-form-field label="Dirección" [(value)]="direccion" />
          <sgfidm-form-field label="Teléfono" [(value)]="telefono" />
        </div>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" (click)="cancelar()">Cancelar</sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'140px'" [disabled]="!nombre().trim()" (click)="guardar()">Crear sucursal</sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .sucursal-form { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .sucursal-form__grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px 24px; }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    @media (max-width: 900px) { .sucursal-form__grid { grid-template-columns: 1fr; } }
  `,
})
export class RegistrarSucursalComponent {
  private readonly router = inject(Router);
  readonly nombre = signal('');
  readonly direccion = signal('');
  readonly telefono = signal('');

  guardar(): void { this.router.navigate(['/sucursales']); }
  cancelar(): void { this.router.navigate(['/sucursales']); }
}
