import { Component, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** CAJ-08 — Detalle de sesión de caja (modo Solo). */
@Component({
  selector: 'sgfidm-sesion-detalle',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent],
  template: `
    <div class="sesion-detalle-page">
      <header>
        <h1>Sesión {{ codigo }}</h1>
        <p>Detalle de caja · modo Solo</p>
      </header>

      <sgfidm-panel-card>
        <dl>
          <div><dt>Estado</dt><dd>{{ sesion.estado }}</dd></div>
          <div><dt>Esperado</dt><dd>{{ sesion.esperado }}</dd></div>
          <div><dt>Contado</dt><dd>{{ sesion.contado }}</dd></div>
          <div><dt>Diferencia</dt><dd>{{ sesion.dif }}</dd></div>
        </dl>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="volver()">
            Volver
          </sgfidm-button>
          <sgfidm-button type="primary" size="md" [width]="'160px'" [height]="'44px'" (click)="verResumen()">
            Ver resumen de cierre
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .sesion-detalle-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
  `,
})
export class SesionDetalleComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly codigo = this.route.snapshot.paramMap.get('codigo') ?? 'CAJ-018';
  readonly sesion = {
    estado: 'Faltante',
    esperado: '$2,240.00',
    contado: '$2,000.00',
    dif: '−$240.00',
  };

  volver(): void {
    this.router.navigate(['/cash']);
  }

  verResumen(): void {
    this.router.navigate(['/reports/cash', this.codigo]);
  }
}

