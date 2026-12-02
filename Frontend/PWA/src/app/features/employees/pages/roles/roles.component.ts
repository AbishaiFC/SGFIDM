import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';

/** EMP-06 / EMP-07 — Roles y permisos. */
@Component({
  selector: 'sgfidm-roles-empleados',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent],
  template: `
    <div class="roles-page">
      <header>
        <h1>Roles y permisos</h1>
        <p>EMP-06 · definidos en §1.2 del DS · modo Con empleados</p>
      </header>
      <sgfidm-panel-card>
        @for (rol of roles; track rol.nombre) {
          <div class="roles-page__fila">
            <span><strong>{{ rol.nombre }}</strong><small>{{ rol.detalle }}</small></span>
            <sgfidm-button type="tertiary" size="sm" (click)="ver(rol.nombre)">Ver detalle</sgfidm-button>
          </div>
        }
        <footer><sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button></footer>
      </sgfidm-panel-card>
      @if (seleccionado()) {
        <div class="roles-page__dialog">
          <sgfidm-dialog
            variant="confirm"
            title="Rol {{ seleccionado() }}"
            [message]="'Permisos asignados: ' + permisos(seleccionado()!)"
            confirmLabel="Entendido"
            (confirm)="seleccionado.set(null)"
            (cancel)="seleccionado.set(null)"
          />
        </div>
      }
    </div>
  `,
  styles: `
    .roles-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    .roles-page__fila { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 0; border-bottom: 1px solid var(--sgfidm-color-outline-variant); }
    .roles-page__fila strong { display: block; font-size: 13px; }
    .roles-page__fila small { display: block; font-size: 10px; color: var(--sgfidm-color-text-muted); }
    footer { display: flex; justify-content: flex-end; margin-top: 8px; }
    .roles-page__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
  `,
})
export class RolesComponent {
  private readonly router = inject(Router);
  readonly roles = [
    { nombre: 'Cajero', detalle: 'POS, caja y ventas' },
    { nombre: 'Almacenista', detalle: 'Productos e inventario' },
    { nombre: 'Supervisor', detalle: 'Reportes y finanzas' },
  ];
  readonly seleccionado = signal<string | null>(null);

  ver(nombre: string): void { this.seleccionado.set(nombre); }
  permisos(nombre: string): string {
    return (this.roles.find((r) => r.nombre === nombre)?.detalle ?? '') + ' · reports.view';
  }
  volver(): void { this.router.navigate(['/employees']); }
}

