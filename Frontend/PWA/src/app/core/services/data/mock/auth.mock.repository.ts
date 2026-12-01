import { inject } from '@angular/core';
import { Observable, of } from 'rxjs';
import { delay } from 'rxjs/operators';
import { AuthRepository } from '../repositories/auth.repository';
import { User } from '../../../../models/usuario.model';
import { Session } from '../../../../models/sesion.model';

export class AuthMockRepository implements AuthRepository {
  private currentSession: Session | null = null;
  private currentUser: User | null = null;

  login(email: string, password: string): Observable<Session> {
    // Mock: accepts any email with valid password
    const session: Session = {
      id: 'SES-001',
      employeeCode: 'EMP-003',
      role: 'Administrador',
      activeBranch: 'SUC-001',
      start: new Date(),
      expiration: new Date(Date.now() + 30 * 60 * 1000),
      active: true,
    };
    this.currentSession = session;
    this.currentUser = {
      code: 'EMP-003',
      name: 'Ana López',
      role: 'Administrador',
      email: email,
      phone: '',
      branches: ['SUC-001'],
      accountBlocked: false,
      failedAttempts: 0,
    };
    return of(session).pipe(delay(600));
  }

  loginEmployee(code: string, password: string): Observable<Session> {
    const session: Session = {
      id: 'SES-002',
      employeeCode: code,
      role: 'Cajero',
      activeBranch: 'SUC-001',
      start: new Date(),
      expiration: new Date(Date.now() + 30 * 60 * 1000),
      active: true,
    };
    this.currentSession = session;
    this.currentUser = {
      code,
      name: 'Cajero',
      role: 'Cajero',
      email: '',
      phone: '',
      branches: ['SUC-001'],
      accountBlocked: false,
      failedAttempts: 0,
    };
    return of(session).pipe(delay(600));
  }

  verifyOTP(code: string, otp: string): Observable<Session> {
    return of(this.currentSession!).pipe(delay(400));
  }

  createAccount(data: { name: string; email: string; password: string }): Observable<Session> {
    const session: Session = {
      id: 'SES-003',
      employeeCode: 'EMP-003',
      role: 'Administrador',
      activeBranch: 'SUC-001',
      start: new Date(),
      expiration: new Date(Date.now() + 30 * 60 * 1000),
      active: true,
    };
    this.currentSession = session;
    return of(session).pipe(delay(800));
  }

  recoverPassword(email: string): Observable<void> {
    return of(undefined).pipe(delay(500));
  }

  resetPassword(token: string, newPassword: string): Observable<void> {
    return of(undefined).pipe(delay(500));
  }

  logout(): Observable<void> {
    this.currentSession = null;
    this.currentUser = null;
    return of(undefined).pipe(delay(300));
  }

  getCurrentUser(): Observable<User | null> {
    return of(this.currentUser);
  }

  getCurrentSession(): Observable<Session | null> {
    return of(this.currentSession);
  }

  isAuthenticated(): Observable<boolean> {
    return of(!!this.currentSession);
  }
}
