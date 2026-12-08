import { Component, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmPasswordFieldComponent } from '../../../../../shared/components/molecules/password-field/sgfidm-password-field.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmPasswordFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-accept-invitation',
  styleUrl: './accept-invitation.component.scss',
  templateUrl: './accept-invitation.component.html',
})
export class EmployeeAcceptInvitationComponent {
  private readonly router = inject(Router);
  private readonly route = inject(ActivatedRoute);

  readonly name = this.query('name', 'María López');
  readonly code = this.query('code', 'EMP-006');

  password = '';
  confirmPassword = '';
  errorMessage = '';
  confirmError = '';

  onAccept(): void {
    this.errorMessage = '';
    this.confirmError = '';

    if (this.password !== this.confirmPassword) {
      this.errorMessage = 'Las contraseñas no coinciden. Inténtalo de nuevo.';
      this.confirmError = 'Las contraseñas no coinciden.';
      return;
    }

    if (!this.isValid(this.password)) {
      this.errorMessage =
        'La contraseña debe incluir al menos 8 caracteres, 1 letra mayúscula y 1 número.';
      return;
    }

    this.router.navigate(['/auth/employee/login']);
  }

  private query(key: string, fallback: string): string {
    return this.route.snapshot.queryParamMap.get(key) ?? fallback;
  }

  // ToDo. Centralizar función de validación de contraseña
  private isValid(password: string): boolean {
    return password.length >= 8 && /[A-Z]/.test(password) && /\d/.test(password);
  }
}
