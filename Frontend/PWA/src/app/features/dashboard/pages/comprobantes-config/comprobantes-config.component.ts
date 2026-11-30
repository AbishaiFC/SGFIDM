import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { SgfidmSwitchComponent } from '../../../../shared/components/atoms/switch/sgfidm-switch.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** CONF-11 — Comprobantes e impresión (modo Solo). */
@Component({
  selector: 'sgfidm-comprobantes-config',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmSelectComponent, SgfidmSwitchComponent, SgfidmButtonComponent],
  template: `
    <div class="config-subview">
      <header>
        <h1>Comprobantes e impresión</h1>
        <p>CONF-11 · preferencias de salida · modo Solo</p>
      </header>
      <sgfidm-panel-card>
        <div class="config-subview__grid">
          <sgfidm-select
            label="Tamaño de papel"
            [options]="tamanos"
            [(value)]="tamano"
            ariaLabel="Tamaño de papel"
          />
          <sgfidm-select
            label="Formato preferido"
            [options]="formatos"
            [(value)]="formato"
            ariaLabel="Formato preferido"
          />
        </div>
        <div class="config-subview__fila">
          <span><strong>Impresora térmica</strong><small>Impresión automática al registrar venta</small></span>
          <sgfidm-switch label="Impresión automática" [(checked)]="impresionAutomatica" />
        </div>
        <footer><sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button></footer>
      </sgfidm-panel-card>
    </div>
  `,
  styles: `
    .config-subview { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .config-subview__grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px 24px; }
    .config-subview__fila { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 0; border-bottom: 1px solid var(--sgfidm-color-outline-variant); }
    .config-subview__fila strong { display: block; font-size: 13px; }
    .config-subview__fila small { display: block; font-size: 10px; color: var(--sgfidm-color-text-muted); }
    footer { display: flex; justify-content: flex-end; margin-top: 8px; }
    @media (max-width: 900px) { .config-subview__grid { grid-template-columns: 1fr; } }
  `,
})
export class ComprobantesConfigComponent {
  private readonly router = inject(Router);
  readonly tamanos = ['80 mm', 'A4'];
  readonly formatos = ['Térmico', 'PDF'];
  readonly tamano = signal('80 mm');
  readonly formato = signal('Térmico');
  readonly impresionAutomatica = signal(false);

  volver(): void { this.router.navigate(['/dashboard/configuracion']); }
}
