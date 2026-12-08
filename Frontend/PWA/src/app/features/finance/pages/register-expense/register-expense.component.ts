import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDividerComponent } from '../../../../shared/components/atoms/divider/sgfidm-divider.component';
import { SgfidmIconButtonComponent } from '../../../../shared/components/atoms/icon-button/sgfidm-icon-button.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { SgfidmSegmentedButtonComponent } from '../../../../shared/components/molecules/segmented-button/sgfidm-segmented-button.component';

interface Gasto {
  code: string;
  monto: number;
  concepto: string;
  description?: string;
  categoria?: string;
  metodo: string;
  referencia?: string;
  vinculadocash: boolean;
  fechaCreacion: string;
}

/**
 * FIN-08 — Finanzas: Registrar gasto (Módulo 08), drawer en mode Solo
 * (Figma 1145:85135). Se muestra sobre el listado de Gastos (FIN-03).
 *
 * El shell del drawer y el control segmentado de método se construyen con
 * tokens SGFIDM: el DS no tiene molécula de drawer ni de segmented control
 * (sgfidm-dialog es solo confirm/destructive).
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, FormsModule, SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmButtonComponent, SgfidmDividerComponent, SgfidmIconButtonComponent, SgfidmSegmentedButtonComponent, SgfidmSelectComponent],
  selector: 'sgfidm-registrar-gasto',
  styleUrl: './register-expense.component.scss',
  templateUrl: './register-expense.component.html',
})
export class RegistrarGastoComponent {
  private readonly router = inject(Router);

  readonly code = signal('GAS-00049');
  readonly monto = signal('650.00');
  readonly concepto = signal('Compra urgente de leche entera y café de grano para barra');
  readonly description = signal(
    'Surtido de emergencia en tienda local por agotamiento de insumos turno de la tarde.',
  );
  readonly categoria = signal('Insumos y materia prima (CATF-001)');
  readonly metodo = signal('Efectivo');
  readonly referencia = signal('Ticket OXXO #44921 / Don Pedro Café');

  readonly business = 'Mi business';
  readonly registrador = 'Ana Martínez';
  readonly metodos = ['Efectivo', 'Tarjeta', 'Transferencia', 'Otro'];
  readonly categoriasGasto = ['Sin categoría', 'Insumos y materia prima (CATF-001)', 'Servicios básicos (CATF-002)', 'Mantenimiento (CATF-003)'];
  readonly maxConcepto = 120;
  readonly maxDescripcion = 500;
  readonly error = signal('');

  readonly cashOpen = RegistrarGastoComponent.readCashOpen();
  readonly sincash = computed(() => this.metodo() === 'Efectivo' && !this.cashOpen);

  get descripcionLength(): number {
    return this.description().length;
  }

  onRegistrar(): void {
    const monto = Number(this.monto().replace(/,/g, ''));
    if (!Number.isFinite(monto) || monto <= 0) {
      this.error.set('El monto debe ser mayor a cero.');
      return;
    }
    const concepto = this.concepto().trim();
    if (!concepto) {
      this.error.set('El concepto es obligatorio.');
      return;
    }
    if (concepto.length > this.maxConcepto) {
      this.error.set(`El concepto no puede superar los ${this.maxConcepto} caracteres.`);
      return;
    }
    if (!this.metodo()) {
      this.error.set('Selecciona un método de pago.');
      return;
    }

    const gasto: Gasto = {
      code: this.code(),
      monto,
      concepto,
      description: this.description().trim() || undefined,
      categoria: this.categoria() === 'Sin categoría' ? undefined : this.categoria(),
      metodo: this.metodo(),
      referencia: this.referencia().trim() || undefined,
      vinculadocash: this.metodo() === 'Efectivo' && this.cashOpen,
      fechaCreacion: new Date().toISOString(),
    };

    try {
      const existentes: Gasto[] = JSON.parse(localStorage.getItem('sgfidm-gastos') || '[]');
      localStorage.setItem('sgfidm-gastos', JSON.stringify([...existentes, gasto]));
      // INICIO-02: el primer gasto completa el ítem del checklist.
      localStorage.setItem('sgfidm-primer-gasto', 'true');
    } catch {
      // Sin almacenamiento: el drawer conserva los valores en memoria.
    }
    this.cerrar();
  }

  cerrar(): void {
    this.router.navigate(['/dashboard']);
  }

  private static readCashOpen(): boolean {
    try {
      return !!localStorage.getItem('sgfidm-cash-open');
    } catch {
      return false;
    }
  }
}

