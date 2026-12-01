import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject } from '@angular/core';
import { Router, RouterLink } from '@angular/router';
import { AuthRepository } from '../../../../../app/core/services/data/repositories/auth.repository';
import { SgfidmPinFieldComponent } from '../../../../shared/components/molecules/pin-field/sgfidm-pin-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmAuthCardComponent } from '../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';

@Component({
  standalone: true,
  imports: [RouterLink, SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmPinFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-employee-verify-phone',
  styleUrl: './employee-verify-phone.component.scss',
  templateUrl: './employee-verify-phone.component.html',
})
export class EmployeeVerifyPhoneComponent {
  private readonly auth = inject(AuthRepository);
  private readonly router = inject(Router);

  readonly codigo = EmployeeVerifyPhoneComponent.readState('codigo');
  otp = '';
  errorMessage = '';
  isLoading = false;

  verify(otp: string): void {
    this.otp = otp;
    this.errorMessage = '';
    if (otp.length !== 6) {
      this.errorMessage = 'Ingresa los 6 dígitos del código.';
      return;
    }

    this.isLoading = true;
    this.auth.verifyOTP(this.codigo, otp).subscribe({
      next: () => {
        this.isLoading = false;
        this.router.navigate(['/auth/employee/access-setup']);
      },
      error: () => {
        this.isLoading = false;
        this.errorMessage = 'El código no es válido o expiró. Solicita uno nuevo.';
      },
    });
  }

  resend(): void {
    this.errorMessage = '';
    this.otp = '';
  }

  private static readState(key: string): string {
    try {
      const state = window.history.state as Record<string, unknown> | null;
      return typeof state?.[key] === 'string' ? (state[key] as string) : 'EMP-001';
    } catch {
      return 'EMP-001';
    }
  }
}
