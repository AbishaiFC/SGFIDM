import { Component, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { AuthRepository } from '../../../../../app/core/services/data/repositories/auth.repository';
import {
  LoginSubmitDto,
  SgfidmLoginOrganismComponent,
} from '../../../../shared/components/organisms/login/sgfidm-login-organism.component';
import { SgfidmIconComponent } from '../../../../shared/components/atoms/icon/sgfidm-icon.component';

@Component({
  standalone: true,
  imports: [CommonModule, RouterLink, SgfidmLoginOrganismComponent, SgfidmIconComponent],
  selector: 'sgfidm-login',
  styleUrl: './login.component.scss',
  templateUrl: './login.component.html',
})
export class LoginComponent {
  private readonly auth = inject(AuthRepository);
  private readonly router = inject(Router);

  readonly isLoading = signal(false);
  readonly errorMessage = signal('');

  onSubmit(datos: LoginSubmitDto): void {
    this.isLoading.set(true);
    this.errorMessage.set('');

    this.auth.login(datos.email, datos.password).subscribe({
      next: (sesion) => {
        try {
          localStorage.setItem('sgfidm-sesion', JSON.stringify(sesion));
        } catch {
        }
        this.auth.obtenerUsuarioActual().subscribe((usuario) => {
          try {
            localStorage.setItem('sgfidm-usuario', JSON.stringify(usuario ?? {}));
          } catch {
          }
        });
        this.isLoading.set(false);
        this.router.navigate(['/dashboard']);
      },
      error: () => {
        this.isLoading.set(false);
        this.errorMessage.set('Credenciales inválidas. Inténtalo de nuevo.');
      },
    });
  }
}
