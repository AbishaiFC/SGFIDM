import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmAuthCardComponent } from '../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';

@Component({
  standalone: true,
  imports: [SgfidmIconComponent, RouterLink, SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-recovery-sent',
  styleUrl: './recovery-sent.component.scss',
  templateUrl: './recovery-sent.component.html',
})
export class RecoverySentComponent {
  /** Correo recibido desde AUTH-02 vía navigation state (nunca en la URL). */
  readonly email = RecoverySentComponent.readEmailFromState();
  isSending = false;

  get maskedEmail(): string {
    if (!this.email) {
      return 'a•••••@empresa.com';
    }

    const [local, domain] = this.email.split('@');
    if (!domain) {
      return this.email;
    }

    return `${local?.charAt(0) || 'a'}•••••@${domain}`;
  }

  onEnviarDeNuevo(): void {
    if (this.isSending) {
      return;
    }

    this.isSending = true;
    setTimeout(() => {
      this.isSending = false;
    }, 800);
  }

  private static readEmailFromState(): string {
    try {
      const state = window.history.state as { email?: unknown } | null;
      return typeof state?.email === 'string' ? state.email : '';
    } catch {
      return '';
    }
  }
}
