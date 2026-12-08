import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  selector: 'sgfidm-registrar-employee',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmSelectComponent, SgfidmButtonComponent],
  template: `
    <div class="employee-form">
      <header>
        <h1>Registrar employee</h1>
        <p>EMP-02 · invitación por email · mode Con employees</p>
      </header>
      <sgfidm-panel-card>
        <div class="employee-form__grid">
          <sgfidm-form-field label="name" [(value)]="name" />
          <sgfidm-form-field label="email" type="email" [(value)]="email" />
          <sgfidm-select label="Rol" [options]="roles" [(value)]="rol" />
          <sgfidm-select label="branch" [options]="branches" [(value)]="branch" />
        </div>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" (click)="cancelar()">Cancelar</sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'150px'" [disabled]="!name().trim() || !email().trim()" (click)="guardar()">
            Enviar invitación
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .employee-form { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .employee-form__grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px 24px; }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    @media (max-width: 900px) { .employee-form__grid { grid-template-columns: 1fr; } }
  `,
})
export class RegistrarEmpleadoComponent {
  private readonly router = inject(Router);
  readonly name = signal('');
  readonly email = signal('');
  readonly roles = ['Cajero', 'Almacenista', 'Supervisor'];
  readonly rol = signal('Cajero');
  readonly branches = ['SUC-001 · Centro'];
  readonly branch = signal('SUC-001 · Centro');

  guardar(): void { this.router.navigate(['/employees']); }
  cancelar(): void { this.router.navigate(['/employees']); }
}

