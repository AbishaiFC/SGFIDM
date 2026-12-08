import { Component, DestroyRef, inject } from '@angular/core';
import { Router, RouterLink } from '@angular/router';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmPinFieldComponent } from '../../../../../shared/components/molecules/pin-field/sgfidm-pin-field.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';
import { AuthRepository } from '../../../../../core/services/data/repositories/auth.repository';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmPinFieldComponent, SgfidmButtonComponent, RouterLink],
  selector: 'sgfidm-employee-verify-phone',
  styleUrl: './verify-phone.component.scss',
  templateUrl: './verify-phone.component.html',
})
export class EmployeeVerifyPhoneComponent {
  private readonly auth = inject(AuthRepository);
  private readonly router = inject(Router);
  private readonly timer = 5; // Minutes

  remainingTime = '05:00'
  // ToDo Implementar timer de expiración usando Signals y Computed, se debe mostra el contador de cuenta regresiva segundo a segundo

  constructor() {
    const timerId = setInterval(() => {

    })

    const destroyRef = inject(DestroyRef);
    destroyRef.onDestroy(() => timerId);
  }

  readonly code = EmployeeVerifyPhoneComponent.readState('code');
  otp = '';
  errorMessage = '';
  isLoading = false;
  isResending = false;

  onVerify(otp: string): void {
    this.otp = otp;
    this.errorMessage = '';
    if (otp.length !== 6) {
      this.errorMessage = 'Ingresa los 6 dígitos del código.';
      return;
    }

    this.isLoading = true;
    this.auth.verifyOTP(this.code, otp).subscribe({
      next: () => {
        this.isLoading = false;

        // ToDo: Implementar un mensaje mediante el PopUp de type Modal de Número Verifcado

        this.router.navigate(['/auth/employee/login']);
      },
      error: () => {
        this.isLoading = false;
        this.errorMessage = 'El código no es válido o expiró. Solicita uno nuevo.';
      },
    });
  }

  onResend(): void {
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
