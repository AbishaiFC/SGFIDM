import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { AuthRepository } from '../../../../../core/services/data/repositories/auth.repository';
import { SgfidmPasswordFieldComponent } from '../../../../../shared/components/molecules/password-field/sgfidm-password-field.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmPasswordFieldComponent, SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-reset-password',
  styleUrl: './reset-password.component.scss',
  templateUrl: './reset-password.component.html',
})
export class ResetPasswordComponent {
  private readonly auth = inject(AuthRepository);
  private readonly router = inject(Router);
  private readonly route = inject(ActivatedRoute);

  readonly token = this.route.snapshot.queryParamMap.get('token') ?? '';

  newPassword = '';
  confirmPassword = '';
  errorMessage = '';
  errorEyebrow = '';
  confirmError = '';
  isLoading = false;

  get invalidLink(): boolean {
    return !this.token;
  }

  onSave(): void {
    this.errorMessage = '';
    this.errorEyebrow = '';
    this.confirmError = '';

    if (this.newPassword !== this.confirmPassword) {
      this.errorEyebrow = 'CONTRASEÑAS NO COINCIDEN';
      this.errorMessage = 'Las contraseñas no coinciden. Inténtalo de nuevo.';
      this.confirmError = 'Las contraseñas no coinciden.';
      return;
    }

    if (!this.isValidPassword(this.newPassword)) {
      this.errorEyebrow = 'CONTRASEÑA NO VÁLIDA';
      this.errorMessage =
        'La contraseña debe incluir al menos 8 caracteres, 1 letra mayúscula y 1 número.';
      return;
    }

    this.isLoading = true;
    this.auth.resetPassword(this.token, this.newPassword).subscribe({
      next: () => {
        this.isLoading = false;
        this.router.navigate(['/auth/admin/password-reset-success']);
      },
      error: () => {
        this.isLoading = false;
        this.errorEyebrow = 'NO SE PUDO GUARDAR';
        this.errorMessage = 'No se pudo actualizar la contraseña. Solicita un nuevo enlace.';
      },
    });
  }

  onGetNewLink(): void {
    this.router.navigate(['/auth/admin/recover-account']);
  }

  private isValidPassword(password: string): boolean {
    return password.length >= 8 && /[A-Z]/.test(password) && /\d/.test(password);
  }
}
