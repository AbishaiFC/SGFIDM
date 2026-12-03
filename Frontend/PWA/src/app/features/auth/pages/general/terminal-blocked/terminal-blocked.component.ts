import { Component, inject, signal, viewChild } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmPinFieldComponent } from '../../../../../shared/components/molecules/pin-field/sgfidm-pin-field.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';


@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmPinFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-terminal-blocked',
  styleUrl: './terminal-blocked.component.scss',
  templateUrl: './terminal-blocked.component.html',
})
export class TerminalBlockedComponent {
  private readonly router = inject(Router);
  private readonly pinField = viewChild(SgfidmPinFieldComponent);

  readonly attempts = signal(0);
  readonly locked = signal(false);
  readonly errorMessage = signal('');
  readonly currentPin = signal('');
  readonly pinConfigured = TerminalBlockedComponent.readPin() !== null;

  onUnlock(): void {
    if (this.locked()) {
      return;
    }

    const storedPin = TerminalBlockedComponent.readPin();
    const pin = this.currentPin();

    if (!storedPin) {
      this.errorMessage.set('No tienes un PIN configurado. Configúralo desde Mi perfil.');
      return;
    }
    if (pin.length !== 6) {
      this.errorMessage.set('Ingresa los 6 dígitos del PIN.');
      return;
    }
    if (pin === storedPin) {
      this.router.navigate(['/pos']);
      return;
    }

    const newAttempts = this.attempts() + 1;
    this.attempts.set(newAttempts);
    if (newAttempts >= 5) {
      this.locked.set(true);
      this.errorMessage.set(
        '5 intentos fallidos. La terminal seguirá bloqueada; reautentícate para continuar.',
      );
    } else {
      this.errorMessage.set(`PIN incorrecto. Intentos restantes: ${5 - newAttempts}.`);
    }
    this.currentPin.set('');
    this.pinField()?.clear();
  }

  onReauthenticate(): void {
    this.router.navigate(['/auth/employee/login']);
  }

  private static readPin(): string | null {
    try {
      return localStorage.getItem('sgfidm-pin');
    } catch {
      return null;
    }
  }
}