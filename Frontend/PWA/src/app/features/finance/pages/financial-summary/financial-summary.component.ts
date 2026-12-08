import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmFinanzasOrganismComponent } from '../../../../shared/components/organisms/finance/sgfidm-finance-organism.component';

/**
 * FIN-01 — Finanzas: Resumen financiero (Módulo 08), mode Solo.
 * Compone el organismo canónico del DS con las actions disponibles.
 *
 * FIN-02..07 ya están enlazados a sus vistas. Queda pendiente la vinculación
 * retroactiva de gastos no vinculados a cash.
 */
@Component({
  standalone: true,
  imports: [SgfidmFinanzasOrganismComponent],
  selector: 'sgfidm-resumen-financiero',
  template: `
    <sgfidm-finanzas-organism
      (verMovimientos)="ir('/finance/movimientos')"
      (registrarGasto)="registrarGasto()"
      (registrarIngreso)="ir('/finance/income/registrar')"
      (analisis)="ir('/finance/analisis')"
      (categoriasFinancieras)="ir('/finance/categories')"
      (gestionarCategorias)="ir('/finance/categories')"
    />
    @if (info()) {
      <p class="resumen-financiero__info" role="status">{{ info() }}</p>
    }
  `,
  styles: `
    .resumen-financiero__info {
      margin: 12px 0 0;
      font-size: 11px;
      color: var(--sgfidm-color-warning, #9a6b14);
      font-family: var(--sgfidm-font-family);
    }
  `,
})
export class ResumenFinancieroComponent {
  private readonly router = inject(Router);

  readonly info = signal('');

  registrarGasto(): void {
    this.info.set('');
    this.router.navigate(['/finance/expenses/registrar']);
  }

  ir(route: string): void {
    this.info.set('');
    this.router.navigateByUrl(route);
  }

  pendiente(id: string, name: string): void {
    this.info.set(`ToDo ${id}: «${name}» pendiente de implementar.`);
  }
}


