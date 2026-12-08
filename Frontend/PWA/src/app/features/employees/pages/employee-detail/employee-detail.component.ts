import { Component, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';
import { SgfidmTabsComponent } from '../../../../shared/components/atoms/tabs/sgfidm-tabs.component';

@Component({
  selector: 'sgfidm-detail-employee',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent, SgfidmTabsComponent],
  template: `
    <div class="detail-employee">
      <header>
        <div>
          <h1>{{ code }} · {{ name }}</h1>
          <p>EMP-03 / EMP-05 · gestión del employee</p>
        </div>
        <sgfidm-button type="tertiary" size="sm" (click)="volver()">Volver</sgfidm-button>
      </header>

      <sgfidm-tabs [tabs]="tabs" [activeTab]="tab()" (tabClick)="tab.set($event)" />

      <sgfidm-panel-card>
        @switch (tab()) {
          @case ('data') {
            <dl>
              <div><dt>Rol</dt><dd>Cajero</dd></div>
              <div><dt>branch</dt><dd>SUC-001 · Centro</dd></div>
              <div><dt>email</dt><dd>carlos@minedgio.com</dd></div>
              <div><dt>status</dt><dd>{{ status() }}</dd></div>
            </dl>
          }
          @case ('status de cuenta') {
            <p>EMP-10 · PIN activo, teléfono vinculado, intentos fallidos: 0.</p>
          }
          @case ('Historial de seguridad') {
            <p>EMP-11 · últimos accesos: 10 nov 09:12 · 09 nov 18:40 · 08 nov 08:55.</p>
          }
        }
        <footer>
          <sgfidm-button type="secondary" size="sm" (click)="confirmando.set('edit')">edit</sgfidm-button>
          <sgfidm-button type="secondary" size="sm" (click)="confirmando.set('archive')">archive</sgfidm-button>
          <sgfidm-button type="secondary" size="sm" (click)="confirmando.set('credenciales')">Credenciales</sgfidm-button>
          <sgfidm-button type="primary" size="sm" (click)="actionsAbiertas.set(true)">Acción administrativa</sgfidm-button>
        </footer>
      </sgfidm-panel-card>

      @if (info()) { <p role="status">{{ info() }}</p> }

      @if (confirmando()) {
        <div class="detail-empleado__dialog">
          <sgfidm-dialog
            [variant]="confirmando() === 'archive' ? 'destructive' : 'confirm'"
            [title]="title()"
            [message]="mensaje()"
            [confirmLabel]="confirmLabel()"
            (confirm)="confirmar()"
            (cancel)="confirmando.set(null)"
          />
        </div>
      }

      @if (actionsAbiertas()) {
        <div class="detail-empleado__dialog">
          <div class="detail-empleado__actions">
            <h2>EMP-12 · Acción administrativa</h2>
            @for (action of actions; track action) {
              <sgfidm-button type="secondary" size="sm" [fullWidth]="true" (click)="ejecutar(action)">{{ action }}</sgfidm-button>
            }
            <sgfidm-button type="tertiary" size="sm" (click)="actionsAbiertas.set(false)">Cancelar</sgfidm-button>
          </div>
        </div>
      }
    </div>
  `,
  styles: `
    .detail-employee { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    h2 { font-size: 16px; margin: 0 0 8px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    footer { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    .detail-empleado__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
    .detail-empleado__actions { display: flex; flex-direction: column; gap: 8px; width: min(360px, 100%); padding: 20px; border-radius: 12px; background: var(--sgfidm-color-surface); }
  `,
})
export class DetalleEmpleadoComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly code = this.route.snapshot.paramMap.get('code') ?? 'EMP-003';
  readonly name = 'Carlos Mendoza';
  readonly tabs = ['data', 'status de cuenta', 'Historial de seguridad'];
  readonly tab = signal('data');
  readonly status = signal('Activo');
  readonly confirmando = signal<'edit' | 'archive' | 'credenciales' | null>(null);
  readonly actionsAbiertas = signal(false);
  readonly info = signal('');
  readonly actions = ['Desbloquear', 'Deshabilitar', 'Revocar Sessiones', 'Restablecer PIN'];

  readonly title = () =>
    ({ edit: '¿edit este employee?', archive: '¿archive este employee?', credenciales: '¿Ver credenciales?' })[this.confirmando() ?? 'edit'];
  readonly mensaje = () =>
    ({ edit: 'Podrás ajustar rol, branch y data de contacto.', archive: 'El employee dejará de acceder al sistema. Puedes reactivarlo después.', credenciales: 'Se mostrarán las credenciales vigentes del employee.' })[this.confirmando() ?? 'edit'];
  readonly confirmLabel = () =>
    ({ edit: 'edit', archive: 'archive', credenciales: 'Ver credenciales' })[this.confirmando() ?? 'edit'];

  confirmar(): void {
    const action = this.confirmando();
    this.confirmando.set(null);
    if (action === 'archive') this.status.set('Archivado');
    this.info.set(action ? `EMP-${action === 'edit' ? '04' : action === 'archive' ? '08' : '09'}: ${action} completado.` : '');
  }

  ejecutar(action: string): void {
    this.actionsAbiertas.set(false);
    this.info.set(`EMP-12: «${action}» aplicado a ${this.code}.`);
  }

  volver(): void { this.router.navigate(['/employees']); }
}

