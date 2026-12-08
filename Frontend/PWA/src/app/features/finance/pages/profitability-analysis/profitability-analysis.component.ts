import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../../../shared/components/molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** FIN-06 — Análisis de rentabilidad (mode Solo). */
@Component({
  selector: 'sgfidm-analisis-rentabilidad',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmIndicatorCardComponent, SgfidmButtonComponent],
  template: `
    <div class="analisis-page">
      <header>
        <div>
          <h1>Análisis de rentabilidad</h1>
          <p>Estimaciones sobre precios base y costo congelado · mode Solo</p>
        </div>
        <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="volver()">
          Volver
        </sgfidm-button>
      </header>
      <div class="analisis-page__indicadores">
        @for (ind of indicadores; track ind.eyebrow) {
          <sgfidm-indicator-card [eyebrow]="ind.eyebrow" [value]="ind.value" [delta]="ind.delta" />
        }
      </div>
      <sgfidm-panel-card>
        <h2>Lectura rápida</h2>
        <p>
          La utilidad broute se estima con el precio base y el costo de adquisición.
          No incluye gastos operativos ni impuestos.
        </p>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .analisis-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    h2 { font-size: 14px; margin: 0 0 8px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .analisis-page__indicadores { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; }
    @media (max-width: 1000px) { .analisis-page__indicadores { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
  `,
})
export class AnalisisRentabilidadComponent {
  private readonly router = inject(Router);
  readonly indicadores = [
    { eyebrow: 'INGRESOS TOTALES', value: '$128,450', delta: '↑ +12.4%' },
    { eyebrow: 'COSTO DE MERCANCÍA', value: '−$52,100', delta: 'Congelado' },
    { eyebrow: 'UTILIDAD Broute', value: '$76,350', delta: 'Margen 59.4%' },
    { eyebrow: 'UTILIDAD NETA', value: '$42,150', delta: 'Estimada · margen 32.8%' },
  ];

  volver(): void { this.router.navigate(['/finance']); }
}

