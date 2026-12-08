import { Component, input, output, computed } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmBadgeComponent } from '../../molecules/../atoms/badge/sgfidm-badge.component';
import { SgfidmEmptyStateComponent } from '../../molecules/empty-state/sgfidm-empty-state.component';

/**
 * DTO para un employee en el organismo Empleados.
 */
export interface EmpleadoDto {
  id: string;
  name: string;
  rol: string;
  status?: 'activo' | 'suspendido' | 'archivado';
  phone?: string;
}

/**
 * SgfidmEmpleadosOrganism — Organismo de Empleados (Módulo 03) del Design System SGFIDM.
 *
 * Organismo de listado de employees: PanelCard con indicadores + lista.
 * Compone PanelCard, IndicatorCard, SgfidmBadge, SgfidmButton, SgfidmEmptyState.
 *
 * Uso:
 *   <sgfidm-employees-organism [employees]="employees()" (action)="onaction($event)" />
 */
@Component({
  selector: 'sgfidm-employees-organism',
  standalone: true,
  imports: [CommonModule, SgfidmPanelCardComponent, SgfidmIndicatorCardComponent, SgfidmBadgeComponent, SgfidmEmptyStateComponent],
  templateUrl: './sgfidm-employees-organism.component.html',
  styleUrl: './sgfidm-employees-organism.component.scss',
})
export class SgfidmEmpleadosOrganismComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  employees = input<EmpleadoDto[]>([]);
  /** Texto del botón de acción rápida (ej. "Agregar employee"). */
  actionLabel = input<string>('');

  // ── Outputs ────────────────────────────────────────────────────────────────
  /** Emite el employee seleccionado con la acción (detail/edit/suspender/archive). */
  action = output<{ employee: EmpleadoDto; type: 'detail' | 'edit' | 'suspender' | 'archive' }>();
  /** Emite al registrar employee (nuevo). */
  nuevo = output<void>();

  // ── Computed ──────────────────────────────────────────────────────────────
  /** Total de employees (eyebrow de IndicatorCard). */
  get totalEmpleados(): string {
    return String(this.employees().length);
  }

  get empleadosActivos(): EmpleadoDto[] {
    return this.employees().filter((e) => (e.status ?? 'activo') === 'activo');
  }

  get empleadosActivosCount(): string {
    return String(this.empleadosActivos.length);
  }

  get deltaActivos(): string {
    return this.empleadosActivos.length === 0 ? 'Sin employees activos' : `${this.empleadosActivos.length} activos`;
  }
}

