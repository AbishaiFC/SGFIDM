import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmNotificationComponent } from '../../molecules/notification/sgfidm-notification.component';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmBadgeComponent } from '../../molecules/../atoms/badge/sgfidm-badge.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';

/**
 * DTO para una alerta operativa.
 */
export interface AlertaDto {
  id: string;
  status: 'alta' | 'media' | 'baja' | 'exito';
  mensaje: string;
  href?: string;
  readonly?: boolean;
}

/**
 * SgfidmAlertasOrganism — Organismo de alerts y notificaciones (Módulo 09) del Design System SGFIDM.
 *
 * Organismo de alerts: listado de Notifications (4 variantes) en un PanelCard.
 * Anatomía (módulo 09): alerts operativas requieren acción inmediata (prioridad Alta/Media).
 *
 * Uso:
 *   <sgfidm-alerts-organism [alerts]="alerts()" (detail)="onDetalle($event)" />
 */
@Component({
  selector: 'sgfidm-alerts-organism',
  standalone: true,
  imports: [CommonModule, SgfidmNotificationComponent, SgfidmPanelCardComponent, SgfidmBadgeComponent, SgfidmIndicatorCardComponent],
  templateUrl: './sgfidm-alerts-organism.component.html',
  styleUrl: './sgfidm-alerts-organism.component.scss',
})
export class SgfidmAlertasOrganismComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  alerts = input<AlertaDto[]>([]);

  // ── Outputs ────────────────────────────────────────────────────────────────
  /** Emite la alerta seleccionada para detail. */
  detail = output<AlertaDto>();

  /** alerts por prioridad (para IndicatorCard de warning level). */
  get alertasAltas(): AlertaDto[] {
    return this.alerts().filter((a) => a.status === 'alta' || a.status === 'media');
  }

  /** Getters para plantilla. */
  get totalAlertas(): string {
    return String(this.alerts().length);
  }
  get altasCount(): string {
    return String(this.alertasAltas.length);
  }
  get altasDelta(): string {
    return this.alertasAltas.length === 0 ? 'Sin críticas' : `${this.alertasAltas.length} requieren acción`;
  }

  /** Badge variant para una alerta. */
  badgeVariant(a: AlertaDto): 'error' | 'warning' | 'info' | 'success' | 'neutral' {
    const map: Record<AlertaDto['status'], 'error' | 'warning' | 'info' | 'success' | 'neutral'> = {
      alta: 'error',
      media: 'warning',
      baja: 'info',
      exito: 'success',
    };
    return map[a.status];
  }

  onDetalle(a: AlertaDto): void {
    this.detail.emit(a);
  }
}

