import { Component, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { AuthRepository } from '../../../../../app/core/services/data/repositories/auth.repository';
import {
  LoginSubmitDto,
  SgfidmLoginOrganismComponent,
} from '../../../../shared/components/organisms/login/sgfidm-login-organism.component';

@Component({
  standalone: true,
  imports: [CommonModule, RouterLink, SgfidmLoginOrganismComponent],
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
      next: (session) => {
        try {
          localStorage.setItem('sgfidm-sesion', JSON.stringify(session));
        } catch {
          // No storage: navigation continues with in-memory state.
        }
        this.auth.getCurrentUser().subscribe((user) => {
          try {
            localStorage.setItem('sgfidm-usuario', JSON.stringify(user ?? {}));
          } catch {
            // No storage: user is kept in memory.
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
