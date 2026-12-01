import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';

/**
 * DTO para una sucursal en el organismo Sucursal.
 */
export interface BranchDto {
  id: string;
  name: string;
  address?: string;
  phone?: string;
  status?: 'activa' | 'archivada' | 'inactiva';
}

/**
 * SgfidmSucursalOrganism — Organismo de Sucursales (Módulo 02) del Design System SGFIDM.
 *
 * Organismo de listado de sucursales: PanelCard con lista + IndicatorCard de totales.
 * Compone PanelCard, IndicatorCard, SgfidmButton, SgfidmTabs.
 *
 * Uso:
 *   <sgfidm-sucursal-organism [sucursales]="sucursales()" (accion)="onAccion($event)" />
 */
@Component({
  selector: 'sgfidm-sucursal-organism',
  standalone: true,
  imports: [CommonModule, SgfidmPanelCardComponent, SgfidmIndicatorCardComponent],
  templateUrl: './sgfidm-sucursal-organism.component.html',
  styleUrl: './sgfidm-sucursal-organism.component.scss',
})
export class SgfidmSucursalOrganismComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  branches = input<BranchDto[]>([]);

  // ── Outputs ────────────────────────────────────────────────────────────────
  /** Emite la sucursal seleccionada con la acción a ejecutar (detalle, editar, archivar, reactivar). */
  action = output<{ branch: BranchDto; actionType: 'detalle' | 'editar' | 'archivar' | 'reactivar' }>();

  // ── Computed ──────────────────────────────────────────────────────────────
  /** Total de sucursales (eyebrow de IndicatorCard). */
  get totalBranches(): string {
    return String(this.branches().length);
  }

  /** Sucursales activas. */
  get activeBranches(): BranchDto[] {
    return this.branches().filter((s) => (s.status ?? 'activa') === 'activa');
  }

  /** Getters para plantilla (valores string). */
  get activeCount(): string {
    return String(this.activeBranches.length);
  }
  get deltaActives(): string {
    return this.activeBranches.length === 1 ? '1 activa' : `${this.activeBranches.length} activas`;
  }
}
