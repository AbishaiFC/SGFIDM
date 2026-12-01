import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPasswordFieldComponent } from '../../../../shared/components/molecules/password-field/sgfidm-password-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmAuthCardComponent } from '../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';

/** AUTH-11 — Set employee personal password (Figma EMP / Set password). */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmPasswordFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-employee-set-password',
  styleUrl: './employee-set-password.component.scss',
  templateUrl: './employee-set-password.component.html',
})
export class EmployeeSetPasswordComponent {
  private readonly router = inject(Router);

  nuevaPassword = '';
  confirmarPassword = '';
  errorMessage = '';
  confirmError = '';

  onGuardar(): void {
    this.errorMessage = '';
    this.confirmError = '';

    if (this.nuevaPassword !== this.confirmarPassword) {
      this.errorMessage = 'Las contraseñas no coinciden. Inténtalo de nuevo.';
      this.confirmError = 'Las contraseñas no coinciden.';
      return;
    }

    if (!this.esValida(this.nuevaPassword)) {
      this.errorMessage =
        'La contraseña debe incluir al menos 8 caracteres, 1 letra mayúscula y 1 número.';
      return;
    }

    // No specific method in AuthRepository for employee password creation.
    // AUTH-14: on login, checks for orphaned cash drawer before proceeding.
    this.router.navigate(['/auth/caja-pendiente']);
  }

  private esValida(password: string): boolean {
    return password.length >= 8 && /[A-Z]/.test(password) && /\d/.test(password);
  }
}
