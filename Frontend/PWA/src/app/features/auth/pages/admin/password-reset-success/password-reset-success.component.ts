import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-password-reset-success',
  styleUrl: './password-reset-success.component.scss',
  templateUrl: './password-reset-success.component.html',
})
export class PasswordResetSuccessComponent {
  /* 
    ToDo: Eliminar esta vista
    Implementarla como un PopUp de type modal que redirija automaqticamente al login 
    y dejar el boton también
  */

  private readonly router = inject(Router);

  onGoToLogin(): void {
    this.router.navigate(['/auth/admin/login']);
  }
}
