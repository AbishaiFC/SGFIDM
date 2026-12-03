import { Component, computed, DestroyRef, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { SgfidmFormFieldComponent } from '../../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';


@Component({
  standalone: true,
  imports: [CommonModule, FormsModule, SgfidmFormFieldComponent, SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-verify-email',
  styleUrl: './verify-email.component.scss',
  templateUrl: './verify-email.component.html',
})
export class VerifyEmailComponent {
  // ToDo: Implementar cuenta regresiva de 60s

  private readonly router = inject(Router);
  readonly email = signal('example@gmail.com');
  readonly isLoading = signal(false);
  readonly resending = signal(false);
  private readonly timerSeconds = 60;
  remainingTime = 60;

  constructor() {
    const timerId = setInterval(() => {

    }, 1000);
    const destroyRef = inject(DestroyRef);
    destroyRef.onDestroy(() => timerId);
  }

  onOpenEmail(): void {
    const val = this.email() || '';
    if (val) window.open(`mailto:${val}`, '_blank');
  }

  onResend(): void {
    this.resending.set(true);
    setTimeout(() => this.resending.set(false), 1500);
  }

  onLogin(): void {
    this.router.navigate(['/auth/admin/login']);
  }

  // ToDo: Al validar automaticamente se navega a inicio de Sesión mientras se muestra un PopUp de Exito estilo modal
}
