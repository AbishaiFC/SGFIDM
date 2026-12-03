import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmPasswordFieldComponent } from '../../../../../shared/components/molecules/password-field/sgfidm-password-field.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmPasswordFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-employee-set-password',
  styleUrl: './set-password.component.scss',
  templateUrl: './set-password.component.html',
})
export class EmployeeSetPasswordComponent {
  private readonly router = inject(Router);

  newPassword = '';
  confirmPassword = '';
  errorMessage = '';
  confirmError = '';

  onSave(): void {
    this.errorMessage = '';
    this.confirmError = '';

    if (this.newPassword !== this.confirmPassword) {
      this.errorMessage = 'Las contraseñas no coinciden. Inténtalo de nuevo.';
      this.confirmError = 'Las contraseñas no coinciden.';
      return;
    }

    if (!this.isValid(this.newPassword)) {
      this.errorMessage =
        'La contraseña debe incluir al menos 8 caracteres, 1 letra mayúscula y 1 número.';
      return;
    }

    // ToDo: No hay método específico en AuthRepository para alta de contraseña de employee.
    // ToDo: al iniciar sesión se comprueba si hay cash huérfana antes de seguir. Mediante un Guard
    this.router.navigate(['/dashboard']);
  }

  private isValid(password: string): boolean {
    return password.length >= 8 && /[A-Z]/.test(password) && /\d/.test(password);
  }
}

