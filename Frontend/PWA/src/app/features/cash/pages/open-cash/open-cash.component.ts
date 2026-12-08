import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/** CAJ-02 Abrir cash — nueva sesión de cash en mode Solo (Figma 1145:86450). */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, FormsModule, SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-open-cash',
  styleUrl: './open-cash.component.scss',
  templateUrl: './open-cash.component.html',
})
export class AbrircashComponent {
  private readonly router = inject(Router);

  readonly business = 'Mi business';
  readonly cajero = 'Ana Martínez · Propietaria';

  fondo = '1,500.00';
  notas = 'Fondo compuesto por 10 billetes de $100 y 10 de $50 para cambio inicial en cash.';
  readonly maxNotas = 200;
  readonly error = signal('');

  get notasLength(): number {
    return this.notas.length;
  }

  get fondoValido(): boolean {
    const valor = Number(this.fondo.replace(/,/g, ''));
    return Number.isFinite(valor) && valor >= 0;
  }

  onAbrir(): void {
    if (!this.fondoValido) {
      this.error.set('Ingresa un fondo inicial válido.');
      return;
    }

    try {
      localStorage.setItem(
        'sgfidm-cash-open',
        JSON.stringify({ fondo: Number(this.fondo.replace(/,/g, '')), notas: this.notas }),
      );
    } catch {
      // Sin almacenamiento: la navegación continúa con el status en memoria.
    }
    this.router.navigate(['/cash']);
  }

  onCancelar(): void {
    this.router.navigate(['/cash']);
  }
}


