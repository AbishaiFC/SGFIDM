import { Component, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** CAJ-08 — detail de sesión de cash (mode Solo). */
@Component({
  selector: 'sgfidm-Session-detail',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent],
  template: `
    <div class="Session-detail-page">
      <header>
        <h1>Sesión {{ code }}</h1>
        <p>detail de cash · mode Solo</p>
      </header>

      <sgfidm-panel-card>
        <dl>
          <div><dt>status</dt><dd>{{ Session.status }}</dd></div>
          <div><dt>Esperado</dt><dd>{{ Session.esperado }}</dd></div>
          <div><dt>Contado</dt><dd>{{ Session.contado }}</dd></div>
          <div><dt>Diferencia</dt><dd>{{ Session.dif }}</dd></div>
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
    .Session-detail-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
  `,
})
export class SessionDetalleComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly code = this.route.snapshot.paramMap.get('code') ?? 'CAJ-018';
  readonly Session = {
    status: 'Faltante',
    esperado: '$2,240.00',
    contado: '$2,000.00',
    dif: '−$240.00',
  };

  volver(): void {
    this.router.navigate(['/cash']);
  }

  verResumen(): void {
    this.router.navigate(['/reports/cash', this.code]);
  }
}

