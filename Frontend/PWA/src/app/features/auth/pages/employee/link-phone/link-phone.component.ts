import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmFormFieldComponent } from '../../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, FormsModule, SgfidmAuthCardComponent, SgfidmFormFieldComponent, SgfidmButtonComponent],
  selector: 'sgfidm-employee-link-phone',
  styleUrl: './link-phone.component.scss',
  templateUrl: './link-phone.component.html',
})
export class EmployeeLinkPhoneComponent {
  private readonly router = inject(Router);

  phone = '';
  errorMessage = '';

  onSendCode(): void {
    // ToDo: Validación de número de telefono ingresado
    this.errorMessage = '';
    if (this.phone.replace(/\D/g, '').length < 10) {
      this.errorMessage = 'Ingresa un número de teléfono válido a 10 dígitos.';
      return;
    }

    this.router.navigate(['/auth/employee/verify-phone'], {
      state: { phone: this.phone },
    });
  }
}
