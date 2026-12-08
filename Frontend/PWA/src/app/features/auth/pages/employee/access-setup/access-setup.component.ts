import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-employee-access-setup',
  styleUrl: './access-setup.component.scss',
  templateUrl: './access-setup.component.html',
})
export class EmployeeAccessSetupComponent {
  private readonly router = inject(Router);

  onLinkPhone(): void {
    this.router.navigate(['/auth/employee/link-phone']);
  }

  onSetPassword(): void {
    this.router.navigate(['/auth/employee/set-password']);
  }
}
