import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

interface branch {
  id: string;
  name: string;
  detail: string;
}

/** AUTH-13 — Selección de branch activa (paso tras el login para employees con 2+ branches). */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmButtonComponent],
  selector: 'sgfidm-select-branch',
  styleUrl: './select-branch.component.scss',
  templateUrl: './select-branch.component.html',
})
export class SelectBranchComponent {
  private readonly router = inject(Router);
  private readonly route = inject(ActivatedRoute);

  /** El propietario usa el selector como filter de consulta (Figma), no como contexto operativo. */
  readonly esfilter = this.route.snapshot.queryParamMap.get('mode') === 'filter';
  readonly branches: branch[] = [
    { id: 'SUC-001', name: 'Matriz', detail: 'Av. Principal 123 · cash 1' },
    { id: 'SUC-002', name: 'branch Norte', detail: 'Blvd. Norte 45 · cash 2' },
    { id: 'SUC-003', name: 'branch Sur', detail: 'Calle Sur 78 · cash 3' },
  ];

  seleccionada = '';

  get subtitulo(): string {
    return this.esfilter
      ? 'filter de consulta, no contexto operativo'
      : 'Selecciona la branch activa con la que vas a operar.';
  }

  seleccionar(id: string): void {
    this.seleccionada = id;
  }

  onContinuar(): void {
    if (!this.seleccionada) {
      return;
    }
    this.router.navigate(['/dashboard'], {
      state: { activeBranch: this.seleccionada },
    });
  }

  onVolver(): void {
    this.router.navigate(['/dashboard/settings']);
  }
}

