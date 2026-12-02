import { Component, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** CAJ-06 — Resumen de cierre de una sesión (modo Solo). */
@Component({
  selector: 'sgfidm-resumen-cierre',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent],
  template: `
    <div class="resumen-cierre-page">
      <header>
        <h1>Resumen de cierre · {{ codigo }}</h1>
        <p>CAJ-06 · modo Solo</p>
      </header>

      <sgfidm-panel-card>
        <dl>
          <div><dt>Fondo inicial</dt><dd>$500.00</dd></div>
          <div><dt>Ventas en efectivo</dt><dd>$1,740.00</dd></div>
          <div><dt>Esperado</dt><dd>$2,240.00</dd></div>
          <div><dt>Contado</dt><dd>$2,000.00</dd></div>
          <div><dt>Diferencia</dt><dd class="resumen-cierre-page__diferencia">−$240.00</dd></div>
        </dl>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'160px'" [height]="'44px'" (click)="volver()">
            Ver detalle de sesión
          </sgfidm-button>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="aReportes()">
            Reportes
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .resumen-cierre-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    .resumen-cierre-page__diferencia { color: var(--sgfidm-color-error); }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
  `,
})
export class ResumenCierreComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly codigo = this.route.snapshot.paramMap.get('codigo') ?? 'CAJ-018';

  volver(): void {
    this.router.navigate(['/cash/sesiones', this.codigo]);
  }

  aReportes(): void {
    this.router.navigate(['/reports/cash']);
  }
}

