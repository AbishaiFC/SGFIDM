import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmFormFieldComponent } from '../../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';

@Component({
  standalone: true,
  imports: [CommonModule, FormsModule, SgfidmFormFieldComponent, SgfidmAuthCardComponent, SgfidmButtonComponent, SgfidmIconComponent],
  selector: 'sgfidm-recover-account',
  styleUrl: './recover-account.component.scss',
  templateUrl: './recover-account.component.html',
})
export class RecoverAccountComponent {
  private readonly router = inject(Router);

  email = '';
  isLoading = false;

  onSendInstructions(): void {
    // ToDo: Validar si se ingreso el email

    if (this.isLoading) {
      return;
    }

    this.isLoading = true;
    this.router.navigate(['/auth/admin/recovery-sent'], { state: { email: this.email } });
  }

  onBackToLogin(): void {
    this.router.navigate(['/auth/admin/login']);
  }
}
