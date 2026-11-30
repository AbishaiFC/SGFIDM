import { Component, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';
import { SgfidmTabsComponent } from '../../../../shared/components/atoms/tabs/sgfidm-tabs.component';
import { SgfidmSwitchComponent } from '../../../../shared/components/atoms/switch/sgfidm-switch.component';

/** SUC-03/05 — Detalle y configuración de sucursal (SUC-04/06/07). */
@Component({
  selector: 'sgfidm-detalle-sucursal',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent, SgfidmTabsComponent, SgfidmSwitchComponent],
  template: `
    <div class="detalle-sucursal">
      <header>
        <div>
          <h1>{{ id }}</h1>
          <p>SUC-03 · detalle de sucursal</p>
        </div>
        <sgfidm-button type="tertiary" size="sm" (click)="volver()">Volver</sgfidm-button>
      </header>
      <sgfidm-tabs [tabs]="tabs" [activeTab]="tab()" (tabClick)="tab.set($event)" />
      <sgfidm-panel-card>
        @switch (tab()) {
          @case ('Datos') {
            <dl>
              <div><dt>Nombre</dt><dd>Sucursal Centro</dd></div>
              <div><dt>Dirección</dt><dd>Av. Principal 123</dd></div>
              <div><dt>Estado</dt><dd>{{ estado() }}</dd></div>
            </dl>
          }
          @case ('Configuración') {
            <div class="detalle-sucursal__fila">
              <span><strong>Métodos de pago propios</strong><small>Heredados de la configuración global</small></span>
              <sgfidm-switch label="Personalizar" [(checked)]="personalizar" />
            </div>
            <p>SUC-05 · la sucursal única usa CONF-02; esta pestaña aplica con sucursales múltiples.</p>
          }
        }
        <footer>
          <sgfidm-button type="secondary" size="sm" (click)="confirmando.set('editar')">Editar</sgfidm-button>
          <sgfidm-button type="destructive" size="sm" (click)="confirmando.set('archivar')">Archivar</sgfidm-button>
        </footer>
      </sgfidm-panel-card>
      @if (aviso()) { <p role="status">{{ aviso() }}</p> }
      @if (confirmando()) {
        <div class="detalle-sucursal__dialog">
          <sgfidm-dialog
            [variant]="confirmando() === 'archivar' ? 'destructive' : 'confirm'"
            [title]="confirmando() === 'archivar' ? '¿Archivar sucursal?' : '¿Editar sucursal?'"
            [message]="confirmando() === 'archivar' ? 'La sucursal dejará de operar. Puedes reactivarla desde el listado.' : 'Podrás ajustar nombre, dirección y teléfono.'"
            [confirmLabel]="confirmando() === 'archivar' ? 'Archivar' : 'Editar'"
            (confirm)="confirmar()"
            (cancel)="confirmando.set(null)"
          />
        </div>
      }
    </div>
  `,
  styles: `
    .detalle-sucursal { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    .detalle-sucursal__fila { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 0; border-bottom: 1px solid var(--sgfidm-color-outline-variant); }
    .detalle-sucursal__fila strong { display: block; font-size: 13px; }
    .detalle-sucursal__fila small { display: block; font-size: 10px; color: var(--sgfidm-color-text-muted); }
    footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    .detalle-sucursal__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
    @media (max-width: 900px) { dl { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
  `,
})
export class DetalleSucursalComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly id = this.route.snapshot.paramMap.get('id') ?? 'SUC-001';
  readonly tabs = ['Datos', 'Configuración'];
  readonly tab = signal('Datos');
  readonly estado = signal('Activa');
  readonly personalizar = signal(false);
  readonly confirmando = signal<'editar' | 'archivar' | null>(null);
  readonly aviso = signal('');

  confirmar(): void {
    const accion = this.confirmando();
    this.confirmando.set(null);
    if (accion === 'archivar') this.estado.set('Archivada');
    this.aviso.set(accion === 'archivar' ? 'SUC-06: sucursal archivada. Puedes reactivarla (SUC-07).' : 'SUC-04: sucursal actualizada.');
  }

  volver(): void { this.router.navigate(['/sucursales']); }
}
