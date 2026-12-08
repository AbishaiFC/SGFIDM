import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { RolesViewModel, type RolePermissionRow } from '../../../../core/data/viewmodels';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';

/** EMP-06 / EMP-07 — Roles y permisos. Los datos vienen de la API mock. */
@Component({
  selector: 'sgfidm-roles-employees',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent],
  template: `
    <div class="roles-page">
      <header>
        <h1>Roles y permisos</h1>
        <p>EMP-06 · roles y permisos gobernados por la API · §1.2</p>
      </header>
      <sgfidm-panel-card>
        @if (vm.loading()) {
          <p class="roles-page__estado">Cargando roles…</p>
        }
        @for (fila of filas(); track fila.role.code) {
          <div class="roles-page__fila">
            <span>
              <strong>{{ fila.role.name }} <small>{{ fila.role.code }}</small></strong>
              <small>{{ fila.role.description }}</small>
              <small class="roles-page__permisos">{{ fila.permissions.length }} permisos · {{ fila.role.kind }}</small>
            </span>
            <sgfidm-button type="tertiary" size="sm" (click)="ver(fila)">Ver detalle</sgfidm-button>
          </div>
        }
        <footer><sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button></footer>
      </sgfidm-panel-card>
      @if (seleccionado()) {
        <div class="roles-page__dialog">
          <sgfidm-dialog
            variant="confirm"
            title="Rol {{ seleccionado()!.role.name }}"
            [message]="permisos(seleccionado()!)"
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
    .roles-page__permisos { color: var(--sgfidm-color-primary) !important; }
    .roles-page__estado { padding: 12px 0; }
    footer { display: flex; justify-content: flex-end; margin-top: 8px; }
    .roles-page__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
  `,
})
export class RolesComponent {
  private readonly router = inject(Router);
  readonly vm = inject(RolesViewModel);
  readonly seleccionado = signal<RolePermissionRow | null>(null);
  readonly filas = this.vm.matrix;

  constructor() {
    this.vm.load();
  }

  ver(fila: RolePermissionRow): void {
    this.seleccionado.set(fila);
  }

  /** Figma EMP-06: el Propietario no se edita; predefinidos no se eliminan. */
  permisos(fila: RolePermissionRow): string {
    const etiquetas = fila.permissions.map((p) => p.label).join(' · ');
    const reglas = [
      fila.editable ? 'Permisos editables' : 'Rol no editable',
      fila.deletable ? 'Eliminable solo sin cuentas' : 'Rol no eliminable',
    ];
    return `${etiquetas || 'Sin permisos'} — ${reglas.join(' · ')}`;
  }

  volver(): void {
    this.router.navigate(['/employees']);
  }
}
