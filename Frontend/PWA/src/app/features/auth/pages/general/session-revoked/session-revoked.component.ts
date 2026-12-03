import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-session-revoked',
  styleUrl: './session-revoked.component.scss',
  templateUrl: './session-revoked.component.html',
})
export class SessionRevokedComponent {
  private readonly router = inject(Router);

  readonly operation = 'VTA-PEND-0042';
  readonly status = 'Operación pendiente · carrito conservado';

  onReauthenticate(): void {
    this.router.navigate(['/auth/employee/login']);
  }
}