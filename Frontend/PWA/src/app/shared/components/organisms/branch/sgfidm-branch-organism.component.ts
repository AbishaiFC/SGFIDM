import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';

/**
 * DTO para una branch en el organismo branch.
 */
export interface branchDTO {
  id: string;
  name: string;
  direction?: string;
  phone?: string;
  status?: 'activa' | 'archivada' | 'inactiva';
}

@Component({
  selector: 'sgfidm-branch-organism',
  standalone: true,
  imports: [CommonModule, SgfidmPanelCardComponent, SgfidmIndicatorCardComponent],
  templateUrl: './sgfidm-branch-organism.component.html',
  styleUrl: './sgfidm-branch-organism.component.scss',
})
export class SgfidmbranchOrganismComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  branches = input<branchDTO[]>([]);

  // ── Outputs ────────────────────────────────────────────────────────────────
  /** Emite la branch seleccionada con la acción a ejecutar (detail, edit, archive, reactive). */
  action = output<{ branch: branchDTO; type: 'detail' | 'edit' | 'archive' | 'reactive' }>();

  // ── Computed ──────────────────────────────────────────────────────────────
  /** Total de branches (eyebrow de IndicatorCard). */
  get totalBranches(): string {
    return String(this.branches().length);
  }

  /** branches activas. */
  get activeBranches(): branchDTO[] {
    return this.branches().filter((s) => (s.status ?? 'activa') === 'activa');
  }

  /** Getters para plantilla (valores string). */
  get countActives(): string {
    return String(this.activeBranches.length);
  }
  get activeDeltas(): string {
    return this.activeBranches.length === 1 ? '1 activa' : `${this.activeBranches.length} activas`;
  }
}

