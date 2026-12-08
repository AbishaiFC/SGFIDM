import { inject } from '@angular/core';
import { Observable, of } from 'rxjs';
import { delay } from 'rxjs/operators';
import { AuthRepository } from '../repositories/auth.repository';
import { User } from '../../../../models/user.model';
import { Session } from '../../../../models/session.model';

export class AuthMockRepository implements AuthRepository {
  private SessionActual: Session | null = null;
  private UserActual: User | null = null;

  login(email: string, password: string): Observable<Session> {
    // Mock: acepta cualquier email con password válida
    const Session: Session = {
      id: 'SES-001',
      empleadocode: 'EMP-003',
      rol: 'Administrador',
      activeBranch: 'SUC-001',
      inicio: new Date(),
      expiracion: new Date(Date.now() + 30 * 60 * 1000),
      activa: true,
    };
    this.SessionActual = Session;
    this.UserActual = {
      code: 'EMP-003',
      name: 'Ana López',
      rol: 'Administrador',
      email: email,
      phone: '',
      branches: ['SUC-001'],
      cuentaBloqueada: false,
      intentosFallidos: 0,
    };
    return of(Session).pipe(delay(600));
  }

  loginEmployee(code: string, password: string): Observable<Session> {
    const Session: Session = {
      id: 'SES-002',
      empleadocode: code,
      rol: 'Cajero',
      activeBranch: 'SUC-001',
      inicio: new Date(),
      expiracion: new Date(Date.now() + 30 * 60 * 1000),
      activa: true,
    };
    this.SessionActual = Session;
    this.UserActual = {
      code,
      name: 'Cajero',
      rol: 'Cajero',
      email: '',
      phone: '',
      branches: ['SUC-001'],
      cuentaBloqueada: false,
      intentosFallidos: 0,
    };
    return of(Session).pipe(delay(600));
  }

  verifyOTP(code: string, otp: string): Observable<Session> {
    return of(this.SessionActual!).pipe(delay(400));
  }

  createAccount(data: { name: string; email: string; password: string }): Observable<Session> {
    const Session: Session = {
      id: 'SES-003',
      empleadocode: 'EMP-003',
      rol: 'Administrador',
      activeBranch: 'SUC-001',
      inicio: new Date(),
      expiracion: new Date(Date.now() + 30 * 60 * 1000),
      activa: true,
    };
    this.SessionActual = Session;
    return of(Session).pipe(delay(800));
  }

  recoveryAccount(email: string): Observable<void> {
    return of(undefined).pipe(delay(500));
  }

  resetPassword(token: string, newPassword: string): Observable<void> {
    return of(undefined).pipe(delay(500));
  }

  logout(): Observable<void> {
    this.SessionActual = null;
    this.UserActual = null;
    return of(undefined).pipe(delay(300));
  }

  getCurrentUser(): Observable<User | null> {
    return of(this.UserActual);
  }

  getCurrentSession(): Observable<Session | null> {
    return of(this.SessionActual);
  }

  isAuthenticated(): Observable<boolean> {
    return of(!!this.SessionActual);
  }
}

