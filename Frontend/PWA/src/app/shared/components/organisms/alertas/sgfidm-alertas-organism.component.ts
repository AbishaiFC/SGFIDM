import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmNotificationComponent } from '../../molecules/notification/sgfidm-notification.component';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmBadgeComponent } from '../../molecules/../atoms/badge/sgfidm-badge.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';

/**
 * DTO para una alerta operativa.
 */
export interface AlertDto {
  id: string;
  status: 'alta' | 'media' | 'baja' | 'exito';
  message: string;
  href?: string;
  readonly?: boolean;
}

/**
 * SgfidmAlertasOrganism — Organismo de Alertas y notificaciones (Módulo 09) del Design System SGFIDM.
 *
 * Organismo de alertas: listado de Notifications (4 variantes) en un PanelCard.
 * Anatomía (módulo 09): alertas operativas requieren acción inmediata (prioridad Alta/Media).
 *
 * Uso:
 *   <sgfidm-alertas-organism [alertas]="alertas()" (detalle)="onDetalle($event)" />
 */
@Component({
  selector: 'sgfidm-alertas-organism',
  standalone: true,
  imports: [CommonModule, SgfidmNotificationComponent, SgfidmPanelCardComponent, SgfidmBadgeComponent, SgfidmIndicatorCardComponent],
  templateUrl: './sgfidm-alertas-organism.component.html',
  styleUrl: './sgfidm-alertas-organism.component.scss',
})
export class SgfidmAlertasOrganismComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  alerts = input<AlertDto[]>([]);

  // ── Outputs ────────────────────────────────────────────────────────────────
  /** Emite la alerta seleccionada para detalle. */
  detail = output<AlertDto>();

  /** Alertas por prioridad (para IndicatorCard de warning level). */
  get highAlerts(): AlertDto[] {
    return this.alerts().filter((a) => a.status === 'alta' || a.status === 'media');
  }

  /** Getters para plantilla. */
  get totalAlerts(): string {
    return String(this.alerts().length);
  }
  get highCount(): string {
    return String(this.highAlerts.length);
  }
  get highDelta(): string {
    return this.highAlerts.length === 0 ? 'Sin críticas' : `${this.highAlerts.length} requieren acción`;
  }

  /** Badge variant para una alerta. */
  badgeVariant(a: AlertDto): 'error' | 'warning' | 'info' | 'success' | 'neutral' {
    const map: Record<AlertDto['status'], 'error' | 'warning' | 'info' | 'success' | 'neutral'> = {
      alta: 'error',
      media: 'warning',
      baja: 'info',
      exito: 'success',
    };
    return map[a.status];
  }

  onDetail(a: AlertDto): void {
    this.detail.emit(a);
  }
}
