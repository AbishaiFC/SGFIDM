import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

type operationMode = 'solo' | 'employees' | 'branches';

/** INICIO-01 — Bienvenida y configuración (status pending_config, §3.2). */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, FormsModule, SgfidmFormFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-welcome-configuracion',
  styleUrl: './welcome-config.component.scss',
  templateUrl: './welcome-config.component.html',
})
export class BienvenidaConfiguracionComponent {
  private readonly router = inject(Router);

  readonly modos: Array<{ id: operationMode; title: string; description: string; icono: string }> = [
    {
      id: 'solo',
      title: 'Trabajo Solo',
      description: 'Ideal si tú atiendes y administras tu business.',
      icono: 'person',
    },
    {
      id: 'employees',
      title: 'Tengo Empleados',
      description: 'Ideal si varias personas trabajan contigo.',
      icono: 'groups',
    },
    {
      id: 'branches',
      title: 'Tengo Sucursales',
      description: 'Ideal si operas en dos o más locales.',
      icono: 'storefront',
    },
  ];

  name = '';
  readonly moneda = 'MXN · Peso mexicano';
  readonly mode = signal<operationMode>('solo');
  readonly errorname = signal('');

  get isValidName(): boolean {
    return this.name.trim().length > 0 && this.name.length <= 60;
  }

  selectMode(id: operationMode): void {
    this.mode.set(id);
  }

  onSave(): void {
    if (!this.isValidName) {
      this.errorname.set('El field está vacío o supera los 60 caracteres.');
      return;
    }
    this.finalize();
  }

  onOmitir(): void {
    this.name = 'Mi business';
    this.mode.set('solo');
    this.finalize();
  }

  private finalize(): void {
    // Valores por defecto y branch implícita SUC-001 (decisión §3.2).
    try {
      localStorage.setItem(
        'sgfidm-business',
        JSON.stringify({
          name: this.name,
          moneda: this.moneda,
          mode: this.mode(),
          activeBranch: 'SUC-001',
        }),
      );
    } catch {
      // Sin almacenamiento: la navegación continúa con el status en memoria.
    }
    this.router.navigate(['/home/first-steps']);
  }
}


