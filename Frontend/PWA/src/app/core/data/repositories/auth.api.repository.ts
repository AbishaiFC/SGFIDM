import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable, map } from 'rxjs';
import { environment } from '../../../../environments/environment';
import { Session } from '../../../models/session.model';
import { User } from '../../../models/user.model';
import { AuthRepository } from '../../services/data/repositories/auth.repository';
import type { LoginResult } from '../models';

function toSession(raw: LoginResult['session'] | Record<string, unknown>): Session {
  const s = raw as unknown as Record<string, unknown>;
  return {
    id: String(s['id']),
    empleadocode: String(s['accountCode']),
    rol: String(s['roleCode']),
    activeBranch: String(s['activeBranchCode']),
    inicio: new Date(String(s['startedAt'])),
    expiracion: new Date(String(s['expiresAt'])),
    activa: s['status'] === 'active',
  };
}

/** Implementación HTTP del contrato AuthRepository legacy. */
@Injectable({ providedIn: 'root' })
export class AuthApiRepository implements AuthRepository {
  private readonly http = inject(HttpClient);
  private readonly url = `${environment.apiBaseUrl}/auth`;

  login(email: string, password: string): Observable<Session> {
    return this.http.post<LoginResult>(`${this.url}/login`, { identifier: email, password }).pipe(map((r) => toSession(r.session)));
  }

  loginEmployee(code: string, password: string): Observable<Session> {
    return this.http.post<LoginResult>(`${this.url}/login-employee`, { identifier: code, password }).pipe(map((r) => toSession(r.session)));
  }

  verifyOTP(code: string, otp: string): Observable<Session> {
    return this.http.post<LoginResult>(`${this.url}/otp`, { code, otp }).pipe(map((r) => toSession(r.session)));
  }

  createAccount(data: { name: string; email: string; password: string }): Observable<Session> {
    return this.http.post<{ code: string }>(`${this.url}/account`, data).pipe(
      map((account) => {
        const now = new Date();
        return {
          id: `SES-${account.code}`,
          empleadocode: account.code,
          rol: 'Administrador',
          activeBranch: environment.implicitBranchCode,
          inicio: now,
          expiracion: new Date(now.getTime() + 30 * 60_000),
          activa: true,
        };
      }),
    );
  }

  recoveryAccount(email: string): Observable<void> {
    return this.http.post<void>(`${this.url}/recovery`, { email });
  }

  resetPassword(token: string, newPassword: string): Observable<void> {
    return this.http.post<void>(`${this.url}/reset-password`, { token, newPassword });
  }

  logout(): Observable<void> {
    return this.http.post<void>(`${this.url}/logout`, {});
  }

  getCurrentUser(): Observable<User | null> {
    return this.http.get<User | null>(`${this.url}/me`);
  }

  getCurrentSession(): Observable<Session | null> {
    return this.http.get<Record<string, unknown> | null>(`${this.url}/session`).pipe(
      map((session) => (session ? toSession(session) : null)),
    );
  }

  isAuthenticated(): Observable<boolean> {
    return this.getCurrentSession().pipe(map((session) => !!session?.activa));
  }
}
