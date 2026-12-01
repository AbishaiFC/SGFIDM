import { Observable } from 'rxjs';
import { User } from '../../../../models/usuario.model';
import { Session } from '../../../../models/sesion.model';

/**
 * Authentication repository contract.
 */
export abstract class AuthRepository {
  abstract login(email: string, password: string): Observable<Session>;
  abstract loginEmployee(code: string, password: string): Observable<Session>;
  abstract verifyOTP(code: string, otp: string): Observable<Session>;
  abstract createAccount(data: { name: string; email: string; password: string }): Observable<Session>;
  abstract recoverPassword(email: string): Observable<void>;
  abstract resetPassword(token: string, newPassword: string): Observable<void>;
  abstract logout(): Observable<void>;
  abstract getCurrentUser(): Observable<User | null>;
  abstract getCurrentSession(): Observable<Session | null>;
  abstract isAuthenticated(): Observable<boolean>;
}
