import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmAuthCardComponent } from '../../../../shared/components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

/**
 * SesionRevocadaPage — AUTH-17, pantalla de bloqueo contextual tras una revocación
 * de sesión durante una operación POS (§2.6).
 *
 * El PIN no puede recuperar una sesión revocada: solo sirve una autenticación
 * válida. No se muestra información sensible de la venta.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmAuthCardComponent, SgfidmButtonComponent],
  selector: 'sgfidm-sesion-revocada',
  styleUrl: './session-revoked.component.scss',
  templateUrl: './session-revoked.component.html',
})
export class SesionRevocadaComponent {
  private readonly router = inject(Router);

  readonly operacion = 'VTA-PEND-0042';
  readonly estado = 'Operación pendiente · carrito conservado';

  onReautenticar(): void {
    this.router.navigate(['/auth/employee/login']);
  }
}

