import { Component, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { AuthRepository } from '../../../../../core/services/data/repositories/auth.repository';
import {
  LoginSubmitDto,
  SgfidmLoginOrganismComponent,
} from '../../../../../shared/components/organisms/login/sgfidm-login-organism.component';
import { SgfidmIconComponent } from '../../../../../shared/components/atoms/icon/sgfidm-icon.component';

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

  onSubmit(data: LoginSubmitDto): void {
    this.isLoading.set(true);
    this.errorMessage.set('');

    this.auth.login(data.email, data.password).subscribe({
      next: (session) => {
        try {
          // Nota: Usar IndexedDB en lugar de LocalStgorage
          localStorage.setItem('sgfidm-session', JSON.stringify(session));
        } catch {
        }
        this.auth.getCurrentUser().subscribe((User) => {
          try {
            localStorage.setItem('sgfidm-user', JSON.stringify(User ?? {}));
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
