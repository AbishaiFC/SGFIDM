import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmSwitchComponent } from '../../../../shared/components/atoms/switch/sgfidm-switch.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** NOT-03 — Preferencias de notificaciones (modo Solo). */
@Component({
  selector: 'sgfidm-preferencias-notificaciones',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmSwitchComponent, SgfidmButtonComponent],
  template: `
    <div class="config-subview">
      <header>
        <h1>Preferencias de notificaciones</h1>
        <p>NOT-03 · qué alertas recibes · modo Solo</p>
      </header>
      <sgfidm-panel-card>
        <div class="config-subview__fila">
          <span><strong>Bajo stock</strong><small>Aviso cuando un producto baje del mínimo</small></span>
          <sgfidm-switch label="Bajo stock" [checked]="true" />
        </div>
        <div class="config-subview__fila">
          <span><strong>Caja pendiente</strong><small>Cierre de caja del día anterior</small></span>
          <sgfidm-switch label="Caja pendiente" [checked]="true" />
        </div>
        <div class="config-subview__fila">
          <span><strong>Ventas del día</strong><small>Resumen al final del día</small></span>
          <sgfidm-switch label="Resumen diario" [(checked)]="resumenDiario" />
        </div>
        <footer>
          <sgfidm-button type="tertiary" size="sm" (click)="verCentro()">Ver notificaciones</sgfidm-button>
          <sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button>
        </footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .config-subview { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .config-subview__fila { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 0; border-bottom: 1px solid var(--sgfidm-color-outline-variant); }
    .config-subview__fila strong { display: block; font-size: 13px; }
    .config-subview__fila small { display: block; font-size: 10px; color: var(--sgfidm-color-text-muted); }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
  `,
})
export class PreferenciasNotificacionesComponent {
  private readonly router = inject(Router);
  readonly resumenDiario = signal(true);

  verCentro(): void { this.router.navigate(['/notificaciones']); }
  volver(): void { this.router.navigate(['/dashboard/configuracion']); }
}
