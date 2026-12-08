import { Component, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** PROD-04 — Edición de producto (mode Solo). */
@Component({
  selector: 'sgfidm-edit-producto',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmSelectComponent, SgfidmButtonComponent],
  template: `
    <div class="edit-producto-page">
      <header>
        <h1>edit producto</h1>
        <p>{{ code }} · Mode Solo</p>
      </header>

      <sgfidm-panel-card>
        <div class="edit-producto-grid">
          <sgfidm-form-field label="name" [(value)]="name" />
          <sgfidm-select label="Categoría" [options]="categorias" [(value)]="categoria" />
          <sgfidm-form-field label="Precio de venta" type="number" [(value)]="precio" />
          <sgfidm-form-field label="Costo de adquisición" type="number" [(value)]="costo" />
        </div>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="cancelar()">
            Cancelar
          </sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'140px'" [height]="'44px'" (click)="guardar()">
            Guardar cambios
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .edit-producto-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .edit-producto-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px 24px; }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    @media (max-width: 900px) { .edit-producto-grid { grid-template-columns: 1fr; } }
  `,
})
export class EditarProductoComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly code = this.route.snapshot.paramMap.get('code') ?? 'PROD-018';
  readonly name = signal('Café de altura');
  readonly precio = signal('185.00');
  readonly costo = signal('92.00');
  readonly categorias = ['Café y té', 'Panadería', 'Accesorios', 'Sin categoría'];
  readonly categoria = signal('Café y té');

  guardar(): void {
    this.router.navigate(['/products', this.code]);
  }

  cancelar(): void {
    this.router.navigate(['/products', this.code]);
  }
}

