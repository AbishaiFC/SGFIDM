import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmAuthCardComponent } from '../../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmButtonComponent } from '../../../../../shared/components/atoms/button/sgfidm-button.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-cash-pending',
  styleUrl: './cash-pending.component.scss',
  templateUrl: './cash-pending.component.html',
})
export class CashPendingComponent {
  private readonly router = inject(Router);

  readonly cash = {
    code: 'CAJ-002',
    status: 'Huérfana',
    branch: 'Mi negocio',
    openedAt: 'Hoy, 08:30 a. m.',
    lastActivity: 'Venta POS-104 · hoy 09:41',
  };

  readonly requestSent = signal(false);

  onRecovery(): void {
    this.router.navigate(['/dashboard/select-branch']);
  }

  onCountAndClose(): void {
    this.router.navigate(['/cash']);
  }

  onRequestIntervention(): void {
    this.requestSent.set(true);
  }
}