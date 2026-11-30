import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** NOT-01 — Centro de notificaciones (modo Solo). */
@Component({
  selector: 'sgfidm-notificaciones',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent],
  template: `
    <div class="notificaciones-page">
      <header>
        <h1>Notificaciones</h1>
        <p>NOT-01 · {{ notificaciones.length }} avisos · modo Solo</p>
      </header>
      <sgfidm-panel-card>
        @for (n of notificaciones; track n.id) {
          <button type="button" class="notificaciones-page__fila" (click)="abrir(n.id)">
            <span class="notificaciones-page__punto" [class.notificaciones-page__punto--leida]="n.leida" aria-hidden="true"></span>
            <span>
              <strong>{{ n.titulo }}</strong>
              <small>{{ n.detalle }} · {{ n.fecha }}</small>
            </span>
          </button>
        }
        <footer>
          <sgfidm-button type="secondary" size="sm" (click)="preferencias()">Preferencias</sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .notificaciones-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .notificaciones-page__fila { display: flex; align-items: flex-start; gap: 12px; width: 100%; padding: 12px 0; border: 0; border-bottom: 1px solid var(--sgfidm-color-outline-variant); background: transparent; text-align: left; cursor: pointer; font-family: inherit; }
    .notificaciones-page__fila strong { display: block; font-size: 13px; color: var(--sgfidm-color-text-primary); }
    .notificaciones-page__fila small { display: block; font-size: 10px; color: var(--sgfidm-color-text-muted); }
    .notificaciones-page__punto { width: 8px; height: 8px; margin-top: 4px; border-radius: 999px; background: var(--sgfidm-color-primary); flex-shrink: 0; }
    .notificaciones-page__punto--leida { background: var(--sgfidm-color-outline-variant); }
    footer { display: flex; justify-content: flex-end; margin-top: 8px; }
  `,
})
export class NotificacionesComponent {
  private readonly router = inject(Router);
  readonly notificaciones = [
    { id: 'NOT-101', titulo: 'Productos con bajo stock', detalle: '8 productos por debajo del mínimo', fecha: 'Hoy 10:42', leida: false },
    { id: 'NOT-102', titulo: 'Caja pendiente de cierre', detalle: 'La caja de ayer sigue abierta', fecha: 'Hoy 09:15', leida: false },
    { id: 'NOT-103', titulo: 'Venta registrada', detalle: 'VTA-1043 por $774.00', fecha: 'Ayer 18:02', leida: true },
  ];

  abrir(id: string): void { this.router.navigate(['/notificaciones', id]); }
  preferencias(): void { this.router.navigate(['/dashboard/configuracion/notificaciones']); }
}
