import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';

/** CONF-07 — Sessiones activas (mode Solo). */
@Component({
  selector: 'sgfidm-Sessiones-activas',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent],
  template: `
    <div class="config-subview">
      <header>
        <h1>Sessiones activas</h1>
        <p>CONF-07 · terminales con sesión vigente · mode Solo</p>
      </header>
      <sgfidm-panel-card>
        @for (Session of Sessiones; track Session.id) {
          <div class="config-subview__fila">
            <span><strong>{{ Session.id }}</strong><small>{{ Session.detail }}</small></span>
            <sgfidm-button type="tertiary" size="sm" (click)="logout(Session.id)">Cerrar</sgfidm-button>
          </div>
        }
        <footer><sgfidm-button type="secondary" size="sm" (click)="volver()">Volver</sgfidm-button></footer>
      </sgfidm-panel-card>
      @if (info()) { <p role="status">{{ info() }}</p> }
      @if (confirmando()) {
        <div class="config-subview__dialog">
          <sgfidm-dialog
            variant="destructive"
            title="¿Cerrar esta sesión?"
            message="La terminal perderá el acceso hasta que se vuelva a autenticar."
            confirmLabel="Cerrar sesión"
            (confirm)="confirmar()"
            (cancel)="confirmando.set(false)"
          />
        </div>
      }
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
    .config-subview__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
  `,
})
export class SessionesActivasComponent {
  private readonly router = inject(Router);
  readonly Sessiones = [
    { id: 'SES-001', detail: 'Terminal POS · CAJ-002 · activa ahora' },
    { id: 'SES-004', detail: 'Terminal oficina · hace 2 h' },
  ];
  readonly confirmando = signal(false);
  readonly info = signal('');
  private seleccionada = '';

  logout(id: string): void {
    this.seleccionada = id;
    this.confirmando.set(true);
  }

  confirmar(): void {
    this.confirmando.set(false);
    this.info.set(`CONF-07: sesión ${this.seleccionada} cerrada.`);
  }

  volver(): void { this.router.navigate(['/dashboard/settings']); }
}

