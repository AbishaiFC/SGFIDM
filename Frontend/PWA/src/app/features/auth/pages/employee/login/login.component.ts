import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmFormFieldComponent } from '../../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmPasswordFieldComponent } from '../../../../../shared/components/molecules/password-field/sgfidm-password-field.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';
import { AuthRepository } from '../../../../../core/services/data/repositories/auth.repository';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent,
    CommonModule,
    FormsModule,
    RouterLink,
    SgfidmAuthCardComponent,
    SgfidmFormFieldComponent,
    SgfidmPasswordFieldComponent,
    SgfidmButtonComponent,
  ],
  selector: 'sgfidm-employee-login',
  styleUrl: './login.component.scss',
  templateUrl: './login.component.html',
})
export class EmployeeLoginComponent {
  private readonly auth = inject(AuthRepository);
  private readonly router = inject(Router);

  code = '';
  password = '';
  errorMessage = '';
  isLoading = false;

  onLogin(): void {
    this.errorMessage = '';
    this.isLoading = true;
    this.auth.loginEmployee(this.code, this.password).subscribe({
      next: () => {
        this.isLoading = false;
        this.router.navigate(['/dashboard'], {
          state: { code: this.code },
        });
      },
      error: () => {
        this.isLoading = false;
        this.errorMessage = 'Credenciales inválidas. Revisa tu código y contraseña.';
      },
    });
  }
}
