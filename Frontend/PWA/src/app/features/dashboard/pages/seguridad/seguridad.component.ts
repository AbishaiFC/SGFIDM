import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmSwitchComponent } from '../../../../shared/components/atoms/switch/sgfidm-switch.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** CONF-04 — Seguridad (modo Solo). */
@Component({
  selector: 'sgfidm-seguridad-config',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmSwitchComponent, SgfidmButtonComponent],
  template: `
    <div class="config-subview">
      <header>
        <h1>Seguridad</h1>
        <p>CONF-04 · políticas del negocio · modo Solo</p>
      </header>
      <sgfidm-panel-card>
        <div class="config-subview__fila">
          <span><strong>PIN de acceso rápido</strong><small>6 dígitos para desbloquear la terminal</small></span>
          <sgfidm-switch label="PIN activo" [(checked)]="pinActivo" />
        </div>
        <div class="config-subview__fila">
          <span><strong>Bloqueo tras intentos fallidos</strong><small>5 intentos · desbloqueo administrativo</small></span>
          <sgfidm-switch label="Bloqueo activo" [checked]="true" [disabled]="true" />
        </div>
        <div class="config-subview__fila">
          <span><strong>Sesiones activas</strong><small>Consulta y cierra sesiones abiertas</small></span>
          <sgfidm-button type="tertiary" size="sm" (click)="sesiones()">Ver sesiones</sgfidm-button>
        </div>
        <footer><sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button></footer>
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
    footer { display: flex; justify-content: flex-end; margin-top: 8px; }
  `,
})
export class SeguridadConfigComponent {
  private readonly router = inject(Router);
  readonly pinActivo = signal(true);

  sesiones(): void { this.router.navigate(['/dashboard/configuracion/sesiones']); }
  volver(): void { this.router.navigate(['/dashboard/configuracion']); }
}
