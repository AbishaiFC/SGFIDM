import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** PROD-05a — Alta de categoría de producto (modo Solo). */
@Component({
  selector: 'sgfidm-nueva-categoria',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmButtonComponent],
  template: `
    <div class="nueva-categoria-page">
      <header>
        <h1>Nueva categoría</h1>
        <p>PROD-05a · el catálogo funciona en modo Solo</p>
      </header>

      <sgfidm-panel-card>
        <div class="nueva-categoria-grid">
          <sgfidm-form-field label="Nombre" [(value)]="nombre" placeholder="Ej. Bebidas frías" />
          <sgfidm-form-field label="Descripción" [(value)]="descripcion" placeholder="Opcional" />
        </div>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="cancelar()">
            Cancelar
          </sgfidm-button>
          <sgfidm-button
            type="primary"
            size="md"
            [width]="'120px'"
            [height]="'44px'"
            [disabled]="!nombre().trim()"
            (click)="guardar()"
          >
            Crear categoría
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .nueva-categoria-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .nueva-categoria-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px 24px; }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    @media (max-width: 900px) { .nueva-categoria-grid { grid-template-columns: 1fr; } }
  `,
})
export class NuevaCategoriaComponent {
  private readonly router = inject(Router);

  readonly nombre = signal('');
  readonly descripcion = signal('');

  guardar(): void {
    this.router.navigate(['/productos/categorias']);
  }

  cancelar(): void {
    this.router.navigate(['/productos/categorias']);
  }
}
