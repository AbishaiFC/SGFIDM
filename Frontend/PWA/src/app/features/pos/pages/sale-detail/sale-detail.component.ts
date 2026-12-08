import { Component, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';

/** POS-06..11 — detail de venta y actions sobre la venta (mode Solo). */
@Component({
  selector: 'sgfidm-detail-venta',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent, SgfidmDialogComponent],
  template: `
    <div class="detail-venta-page">
      <header>
        <div>
          <h1>Venta {{ folio }}</h1>
          <p>POS-06 · solo consulta · mode Solo</p>
        </div>
        <sgfidm-button type="tertiary" size="sm" (click)="volver()">Volver al historial</sgfidm-button>
      </header>

      <sgfidm-panel-card>
        <dl>
          <div><dt>Folio</dt><dd>{{ folio }}</dd></div>
          <div><dt>date</dt><dd>10:42 · 10 nov 2026</dd></div>
          <div><dt>Método de pago</dt><dd>Efectivo</dd></div>
          <div><dt>Productos</dt><dd>3 productos · 7 unidades</dd></div>
          <div><dt>status</dt><dd>{{ status() }}</dd></div>
          <div><dt>Total</dt><dd>$774.00</dd></div>
        </dl>
        <footer>
          <sgfidm-button type="destructive" size="sm" [width]="'120px'" (click)="open('cancelar')">
            Cancelar venta
          </sgfidm-button>
          <sgfidm-button type="secondary" size="sm" [width]="'120px'" (click)="open('devolucion')">
            Devolución
          </sgfidm-button>
          <sgfidm-button type="secondary" size="sm" [width]="'120px'" (click)="open('reembolso')">
            Reembolso
          </sgfidm-button>
          <sgfidm-button type="secondary" size="sm" [width]="'120px'" (click)="open('pendiente')">
            Marcar pendiente
          </sgfidm-button>
        </footer>
      </sgfidm-panel-card>

      @if (info()) { <p role="status">{{ info() }}</p> }

      @if (action()) {
        <div class="detail-venta-page__dialog">
          <sgfidm-dialog
            [variant]="action() === 'cancelar' ? 'destructive' : 'confirm'"
            [title]="tituloDialogo()"
            [message]="mensajeDialogo()"
            [confirmLabel]="confirmationDialogo()"
            (confirm)="confirmar()"
            (cancel)="action.set(null)"
          />
        </div>
      }
    </div>
  `,
  styles: `
    .detail-venta-page { display: flex; flex-direction: column; gap: 16px; font-family: var(--sgfidm-font-family); }
    header { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
    h1 { font-size: 28px; font-weight: 600; margin: 0 0 4px; }
    p { margin: 0; font-size: 12px; color: var(--sgfidm-color-text-secondary); }
    dl { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px 24px; margin: 0; }
    dt { font-size: 10px; color: var(--sgfidm-color-text-muted); }
    dd { margin: 2px 0 0; font-size: 14px; color: var(--sgfidm-color-text-primary); }
    footer { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 8px; margin-top: 8px; }
    .detail-venta-page__dialog { position: fixed; inset: 0; z-index: 60; display: flex; align-items: center; justify-content: center; background: rgba(0,0,0,.4); }
    @media (max-width: 900px) { dl { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
  `,
})
export class DetalleVentaComponent {
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly folio = this.route.snapshot.paramMap.get('folio') ?? 'VTA-1043';
  readonly status = signal('Completada');
  readonly action = signal<'cancelar' | 'devolucion' | 'reembolso' | 'pendiente' | null>(null);
  readonly info = signal('');

  readonly tituloDialogo = () =>
    ({
      cancelar: '¿Cancelar esta venta?',
      devolucion: '¿Registrar devolución?',
      reembolso: '¿Registrar reembolso?',
      pendiente: '¿Marcar como pendiente?',
    })[this.action() ?? 'cancelar'];

  readonly mensajeDialogo = () =>
    ({
      cancelar: 'La venta quedará cancelada en el historial. Esta acción no se puede deshacer.',
      devolucion: 'Se registrará la devolución de los productos de esta venta.',
      reembolso: 'Se registrará el reembolso del importe pagado.',
      pendiente: 'La venta quedará marcada para seguimiento.',
    })[this.action() ?? 'cancelar'];

  readonly confirmationDialogo = () =>
    ({
      cancelar: 'Cancelar venta',
      devolucion: 'Registrar devolución',
      reembolso: 'Registrar reembolso',
      pendiente: 'Marcar pendiente',
    })[this.action() ?? 'cancelar'];

  open(action: 'cancelar' | 'devolucion' | 'reembolso' | 'pendiente'): void {
    this.action.set(action);
  }

  confirmar(): void {
    const action = this.action();
    if (!action) return;
    this.action.set(null);
    if (action === 'cancelar') this.status.set('Cancelada');
    const mensajes = {
      cancelar: `POS-07: venta ${this.folio} cancelada.`,
      devolucion: `POS-08: devolución de ${this.folio} registrada.`,
      reembolso: `POS-09: reembolso de ${this.folio} registrado.`,
      pendiente: `POS-10: venta ${this.folio} marcada como pendiente.`,
    };
    this.info.set(mensajes[action]);
  }

  volver(): void { this.router.navigate(['/pos/historial']); }
}
