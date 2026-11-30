import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmSwitchComponent } from '../../../../shared/components/atoms/switch/sgfidm-switch.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** CONF-03 — Métodos de pago disponibles en el POS (modo Solo). */
@Component({
  selector: 'sgfidm-metodos-pago-config',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmSwitchComponent, SgfidmButtonComponent],
  template: `
    <div class="config-subview">
      <header>
        <h1>Métodos de pago</h1>
        <p>CONF-03 · disponibles en el punto de venta · modo Solo</p>
      </header>
      <sgfidm-panel-card>
        @for (metodo of metodos; track metodo.nombre) {
          <div class="config-subview__fila">
            <span><strong>{{ metodo.nombre }}</strong><small>{{ metodo.detalle }}</small></span>
            <sgfidm-switch [label]="metodo.nombre" [checked]="metodo.activo" [disabled]="metodo.fijo" />
          </div>
        }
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
export class MetodosPagoConfigComponent {
  private readonly router = inject(Router);
  readonly metodos = [
    { nombre: 'Efectivo', detalle: 'Siempre disponible · requiere caja abierta', activo: true, fijo: true },
    { nombre: 'Tarjeta', detalle: 'Débito y crédito', activo: true, fijo: false },
    { nombre: 'Transferencia', detalle: 'SPEI · Sinpe según configuración', activo: true, fijo: false },
  ];

  volver(): void { this.router.navigate(['/dashboard/configuracion']); }
}
