import { Component, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** NOT-02 — Detalle de notificación (modo Solo). */
@Component({
  selector: 'sgfidm-detalle-notificacion',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent],
  template: `
    <div class="detalle-notificacion-page">
      <header>
        <h1>{{ titulo }}</h1>
        <p>NOT-02 · {{ id }} · modo Solo</p>
      </header>
      <sgfidm-panel-card>
        <p class="detalle-notificacion-page__cuerpo">
          {{ mensaje }}
        </p>
        <footer><sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button></footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .detalle-notificacion-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .detalle-notificacion-page__cuerpo { font-size: 14px; line-height: 1.5; color: var(--sgfidm-color-text-primary); }
    footer { display: flex; justify-content: flex-end; margin-top: 8px; }
  `,
})
export class DetalleNotificacionComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly id = this.route.snapshot.paramMap.get('id') ?? 'NOT-101';
  readonly titulo = this.id === 'NOT-102' ? 'Caja pendiente de cierre' : this.id === 'NOT-103' ? 'Venta registrada' : 'Productos con bajo stock';
  readonly mensaje = this.id === 'NOT-102'
    ? 'La caja del día anterior sigue abierta. Revisa el arqueo y ciérrala antes de operar.'
    : this.id === 'NOT-103'
      ? 'La venta VTA-1043 se registró por $774.00 en efectivo. El comprobante está disponible.'
      : 'Hay 8 productos por debajo del stock mínimo. Revisa el inventario y repón existencias.';

  volver(): void { this.router.navigate(['/notifications']); }
}

