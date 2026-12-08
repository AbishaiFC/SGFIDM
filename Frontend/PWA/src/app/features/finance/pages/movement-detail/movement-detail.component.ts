import { Component, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';

/** FIN-09 / FIN-10 — detail de movimiento y anulación (mode Solo). */
@Component({
  selector: 'sgfidm-detail-movimiento',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent],
  template: `
    <div class="detail-movimiento-page">
      <header>
        <h1>Movimiento {{ code }}</h1>
        <p>FIN-09 · mode Solo</p>
      </header>
      <sgfidm-panel-card>
        <dl>
          <div><dt>type</dt><dd>Venta</dd></div>
          <div><dt>date</dt><dd>31 oct</dd></div>
          <div><dt>Concepto</dt><dd>Venta POS: Café de altura</dd></div>
          <div><dt>status</dt><dd>{{ anulado() ? 'Anulado' : 'Activo' }}</dd></div>
          <div><dt>Monto</dt><dd>+$580.00</dd></div>
        </dl>
        <footer>
          <sgfidm-button type="secondary" size="md" [width]="'110px'" [height]="'44px'" (click)="volver()">
            Volver
          </sgfidm-button>
          <sgfidm-button
            type="destructive"
            size="md"
            [width]="'110px'"
            [height]="'44px'"
            [disabled]="anulado()"
            (click)="confirmando.set(true)"
          >
            Anular
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>
      @if (info()) { <p role="status">{{ info() }}</p> }
      @if (confirmando()) {
        <div class="detail-movimiento-page__dialog">
          <sgfidm-dialog
            variant="destructive"
            title="¿Anular este movimiento?"
            message="El movimiento quedará anulado en el historial. Esta acción no se puede deshacer."
            confirmLabel="Anular"
            (confirm)="anular()"
            (cancel)="confirmando.set(false)"
          />
        </div>
      }
    </div>
  `,
  styles: `
    .detail-movimiento-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    .detail-movimiento-page__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
  `,
})
export class DetalleMovimientoComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly code = this.route.snapshot.paramMap.get('code') ?? 'VTA-00231';
  readonly anulado = signal(false);
  readonly confirmando = signal(false);
  readonly info = signal('');

  anular(): void {
    this.anulado.set(true);
    this.confirmando.set(false);
    this.info.set(`FIN-10: movimiento ${this.code} anulado.`);
  }

  volver(): void { this.router.navigate(['/finance/movimientos']); }
}

