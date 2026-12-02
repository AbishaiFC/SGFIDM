import { Component, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';
import { SgfidmTabsComponent } from '../../../../shared/components/atoms/tabs/sgfidm-tabs.component';

/** EMP-03/05 — Detalle y gestión del empleado (EMP-08..12). */
@Component({
  selector: 'sgfidm-detalle-empleado',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent, SgfidmTabsComponent],
  template: `
    <div class="detalle-empleado">
      <header>
        <div>
          <h1>{{ codigo }} · {{ nombre }}</h1>
          <p>EMP-03 / EMP-05 · gestión del empleado</p>
        </div>
        <sgfidm-button type="tertiary" size="sm" (click)="volver()">Volver</sgfidm-button>
      </header>

      <sgfidm-tabs [tabs]="tabs" [activeTab]="tab()" (tabClick)="tab.set($event)" />

      <sgfidm-panel-card>
        @switch (tab()) {
          @case ('Datos') {
            <dl>
              <div><dt>Rol</dt><dd>Cajero</dd></div>
              <div><dt>Sucursal</dt><dd>SUC-001 · Centro</dd></div>
              <div><dt>Correo</dt><dd>carlos@minedgio.com</dd></div>
              <div><dt>Estado</dt><dd>{{ estado() }}</dd></div>
            </dl>
          }
          @case ('Estado de cuenta') {
            <p>EMP-10 · PIN activo, teléfono vinculado, intentos fallidos: 0.</p>
          }
          @case ('Historial de seguridad') {
            <p>EMP-11 · últimos accesos: 10 nov 09:12 · 09 nov 18:40 · 08 nov 08:55.</p>
          }
        }
        <footer>
          <sgfidm-button type="secondary" size="sm" (click)="confirmando.set('editar')">Editar</sgfidm-button>
          <sgfidm-button type="secondary" size="sm" (click)="confirmando.set('archivar')">Archivar</sgfidm-button>
          <sgfidm-button type="secondary" size="sm" (click)="confirmando.set('credenciales')">Credenciales</sgfidm-button>
          <sgfidm-button type="primary" size="sm" (click)="accionesAbiertas.set(true)">Acción administrativa</sgfidm-button>
        </footer>
      </sgfidm-panel-card>

      @if (aviso()) { <p role="status">{{ aviso() }}</p> }

      @if (confirmando()) {
        <div class="detalle-empleado__dialog">
          <sgfidm-dialog
            [variant]="confirmando() === 'archivar' ? 'destructive' : 'confirm'"
            [title]="titulo()"
            [message]="mensaje()"
            [confirmLabel]="confirmLabel()"
            (confirm)="confirmar()"
            (cancel)="confirmando.set(null)"
          />
        </div>
      }

      @if (accionesAbiertas()) {
        <div class="detalle-empleado__dialog">
          <div class="detalle-empleado__acciones">
            <h2>EMP-12 · Acción administrativa</h2>
            @for (accion of acciones; track accion) {
              <sgfidm-button type="secondary" size="sm" [fullWidth]="true" (click)="ejecutar(accion)">{{ accion }}</sgfidm-button>
            }
            <sgfidm-button type="tertiary" size="sm" (click)="accionesAbiertas.set(false)">Cancelar</sgfidm-button>
          </div>
        </div>
      }
    </div>
  `,
  styles: `
    .detalle-empleado { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    h2 { font-size: 16px; margin: 0 0 8px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    footer { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    .detalle-empleado__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
    .detalle-empleado__acciones { display: flex; flex-direction: column; gap: 8px; width: min(360px, 100%); padding: 20px; border-radius: 12px; background: var(--sgfidm-color-surface); }
  `,
})
export class DetalleEmpleadoComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly codigo = this.route.snapshot.paramMap.get('codigo') ?? 'EMP-003';
  readonly nombre = 'Carlos Mendoza';
  readonly tabs = ['Datos', 'Estado de cuenta', 'Historial de seguridad'];
  readonly tab = signal('Datos');
  readonly estado = signal('Activo');
  readonly confirmando = signal<'editar' | 'archivar' | 'credenciales' | null>(null);
  readonly accionesAbiertas = signal(false);
  readonly aviso = signal('');
  readonly acciones = ['Desbloquear', 'Deshabilitar', 'Revocar sesiones', 'Restablecer PIN'];

  readonly titulo = () =>
    ({ editar: '¿Editar este empleado?', archivar: '¿Archivar este empleado?', credenciales: '¿Ver credenciales?' })[this.confirmando() ?? 'editar'];
  readonly mensaje = () =>
    ({ editar: 'Podrás ajustar rol, sucursal y datos de contacto.', archivar: 'El empleado dejará de acceder al sistema. Puedes reactivarlo después.', credenciales: 'Se mostrarán las credenciales vigentes del empleado.' })[this.confirmando() ?? 'editar'];
  readonly confirmLabel = () =>
    ({ editar: 'Editar', archivar: 'Archivar', credenciales: 'Ver credenciales' })[this.confirmando() ?? 'editar'];

  confirmar(): void {
    const accion = this.confirmando();
    this.confirmando.set(null);
    if (accion === 'archivar') this.estado.set('Archivado');
    this.aviso.set(accion ? `EMP-${accion === 'editar' ? '04' : accion === 'archivar' ? '08' : '09'}: ${accion} completado.` : '');
  }

  ejecutar(accion: string): void {
    this.accionesAbiertas.set(false);
    this.aviso.set(`EMP-12: «${accion}» aplicado a ${this.codigo}.`);
  }

  volver(): void { this.router.navigate(['/employees']); }
}

