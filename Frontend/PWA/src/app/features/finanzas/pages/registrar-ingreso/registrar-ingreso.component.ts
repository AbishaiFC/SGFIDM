import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** FIN-07 — Registrar ingreso manual (modo Solo). */
@Component({
  selector: 'sgfidm-registrar-ingreso',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmSelectComponent, SgfidmButtonComponent],
  template: `
    <div class="registrar-ingreso-page">
      <header>
        <h1>Registrar ingreso</h1>
        <p>FIN-07 · ingreso manual extraordinario · modo Solo</p>
      </header>
      <sgfidm-panel-card>
        <div class="registrar-ingreso-page__grid">
          <sgfidm-form-field label="Concepto" [(value)]="concepto" />
          <sgfidm-form-field label="Monto" type="number" [(value)]="monto" />
          <sgfidm-select label="Categoría" [options]="categorias" [(value)]="categoria" />
          <sgfidm-select label="Método" [options]="metodos" [(value)]="metodo" />
        </div>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="cancelar()">
            Cancelar
          </sgfidm-button>
          <sgfidm-button
            type="primary"
            size="md"
            [width]="'140px'"
            [height]="'44px'"
            [disabled]="!concepto().trim() || !monto()"
            (click)="guardar()"
          >
            Registrar ingreso
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .registrar-ingreso-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .registrar-ingreso-page__grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px 24px; }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    @media (max-width: 900px) { .registrar-ingreso-page__grid { grid-template-columns: 1fr; } }
  `,
})
export class RegistrarIngresoComponent {
  private readonly router = inject(Router);
  readonly concepto = signal('');
  readonly monto = signal('');
  readonly categorias = ['Ingresos manuales', 'Ventas', 'Otros ingresos'];
  readonly categoria = signal('Ingresos manuales');
  readonly metodos = ['Efectivo', 'Tarjeta', 'Transferencia'];
  readonly metodo = signal('Efectivo');

  guardar(): void { this.router.navigate(['/finanzas/ingresos']); }
  cancelar(): void { this.router.navigate(['/finanzas']); }
}
