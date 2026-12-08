import { Observable } from 'rxjs';
import { User } from '../../../../models/user.model';
import { Session } from '../../../../models/session.model';

export abstract class AuthRepository {
  abstract login(email: string, password: string): Observable<Session>;
  abstract loginEmployee(code: string, password: string): Observable<Session>;
  abstract verifyOTP(code: string, otp: string): Observable<Session>;
  abstract createAccount(data: { name: string; email: string; password: string }): Observable<Session>;
  abstract recoveryAccount(email: string): Observable<void>;
  abstract resetPassword(token: string, newPassword: string): Observable<void>;
  abstract logout(): Observable<void>;
  abstract getCurrentUser(): Observable<User | null>;
  abstract getCurrentSession(): Observable<Session | null>;
  abstract isAuthenticated(): Observable<boolean>;
}

