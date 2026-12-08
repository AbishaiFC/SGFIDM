/**
 * Backend mock en el cliente. Intercepta SOLO las peticiones a
 * `environment.apiBaseUrl` cuando `environment.useMockData === true`.
 *
 * Para usar el backend real: `useMockData: false` + la URL real.
 * Ni repositorios ni vistas cambian. Las mutaciones se persisten en IndexedDB
 * a través de `MockApiStore`, de modo que sobreviven a recargas y funcionan
 * offline (PWA).
 *
 * Importante: toda operación se ejecuta DESPUÉS de `store.ready`; de lo
 * contrario la primera petición del arranque vería las colecciones vacías.
 */

import { inject } from '@angular/core';
import { HttpErrorResponse, HttpInterceptorFn, HttpResponse } from '@angular/common/http';
import { from, of, switchMap, timer, throwError, type Observable } from 'rxjs';
import { environment } from '../../../../environments/environment';
import type { User } from '../../../models/user.model';
import type { BranchCode, EmployeeCode, RoleCode, Session, SessionCode } from '../models';
import { AUTH_ENDPOINTS, CODE_PREFIXES, isApiResource, type ApiResource } from './api-routes';
import { MockApiStore } from './mock-api.store';

function codeFor(resource: ApiResource, existing: unknown[]): string {
  const prefix = CODE_PREFIXES[resource] ?? 'ITEM';
  let index = existing.length + 1;
  let candidate = `${prefix}-${String(index).padStart(3, '0')}`;
  while (existing.some((item) => codeOf(item) === candidate)) {
    index += 1;
    candidate = `${prefix}-${String(index).padStart(3, '0')}`;
  }
  return candidate;
}

function codeOf(item: unknown): string | undefined {
  if (typeof item !== 'object' || item === null) return undefined;
  const record = item as Record<string, unknown>;
  const code = record['code'] ?? record['id'];
  return typeof code === 'string' ? code : undefined;
}

function fail(status: number, message: string): Observable<never> {
  return throwError(() => new HttpErrorResponse({ status, statusText: message, error: { status, message } }));
}

export const mockApiInterceptor: HttpInterceptorFn = (req, next) => {
  if (!environment.useMockData || !req.url.startsWith(environment.apiBaseUrl)) return next(req);

  const store = inject(MockApiStore);
  const path = req.url.slice(environment.apiBaseUrl.length).split('?')[0];
  const segments = path.split('/').filter(Boolean);
  const method = req.method.toUpperCase();
  const body = (req.body ?? {}) as Record<string, unknown>;

  const handle = (): Observable<HttpResponse<unknown>> => {
    // --- Autenticación -----------------------------------------------------
    if (segments[0] === 'auth') {
      const endpoint = `/${segments.join('/')}`;

      if (endpoint === AUTH_ENDPOINTS.login || endpoint === AUTH_ENDPOINTS.loginEmployee || endpoint === AUTH_ENDPOINTS.otp) {
        const identifier = String(body['identifier'] ?? body['code'] ?? body['email'] ?? '');
        const employee = store.list('employees').find((item) => {
          const e = item as Record<string, unknown>;
          return e['code'] === identifier || e['email'] === identifier;
        }) as Record<string, unknown> | undefined;
        if (!employee) return fail(401, 'Credenciales inválidas');

        const roleCode = String(employee['roleCode'] ?? 'ROL-CAJERO');
        const role = store.get('roles', roleCode);
        const branchCodes = (employee['branchCodes'] ?? []) as string[];
        const sessions = store.list('sessions') as Session[];
        const now = new Date();
        const session: Session = {
          id: `SES-${String(sessions.length + 1).padStart(3, '0')}` as SessionCode,
          accountCode: String(employee['code']) as EmployeeCode,
          roleCode: roleCode as RoleCode,
          activeBranchCode: (branchCodes[0] ?? 'SUC-001') as BranchCode,
          startedAt: now.toISOString(),
          expiresAt: new Date(now.getTime() + 30 * 60_000).toISOString(),
          lastActivityAt: now.toISOString(),
          status: 'active',
        };
        // S1: una sola sesión activa por cuenta; la anterior se revoca.
        for (const old of sessions.filter((s) => s.accountCode === session.accountCode && s.status === 'active')) {
          store.update('sessions', old.id, { status: 'revoked', revokedAt: now.toISOString() });
        }
        store.create('sessions', { ...session, code: session.id });

        const pendingCash = (store.list('cash-sessions') as Array<Record<string, unknown>>).find(
          (c) => c['employeeCode'] === employee['code'] && (c['status'] === 'huérfana' || c['status'] === 'abierta'),
        );
        return of(new HttpResponse({
          status: 200,
          body: {
            session,
            account: store.get('accounts', session.accountCode),
            employee,
            role,
            requiresBranchSelection: branchCodes.length >= 2,
            pendingCashCode: pendingCash ? String(pendingCash['code']) : undefined,
            businessState: 'operational',
          },
        }));
      }

      if (endpoint === AUTH_ENDPOINTS.me) return ok(fromLegacySessionToUser(store));
      if (endpoint === AUTH_ENDPOINTS.session) return ok(activeSession(store));
      if (endpoint === AUTH_ENDPOINTS.logout) {
        const session = activeSession(store);
        if (session) store.update('sessions', session.id, { status: 'closed' });
        return ok(null);
      }
      if (endpoint === AUTH_ENDPOINTS.recovery || endpoint === AUTH_ENDPOINTS.resetPassword) return ok(null);
      if (endpoint === AUTH_ENDPOINTS.account) {
        const created = store.create('accounts', {
          code: `EMP-${String(store.list('accounts').length + 1).padStart(3, '0')}`,
          status: 'active', failedAttempts: 0, pinFailedAttempts: 0,
        });
        return ok(created, 201);
      }
      return fail(404, `Endpoint mock desconocido: ${endpoint}`);
    }

    // --- CRUD genérico -----------------------------------------------------
    const resource = segments[0];
    if (!isApiResource(resource)) return fail(404, `Recurso mock desconocido: ${resource}`);

    const code = segments[1];

    if (method === 'GET' && !code) return ok(store.list(resource));
    if (method === 'GET' && code) {
      const item = store.get(resource, code);
      return item === undefined ? fail(404, `${resource}/${code} no encontrado`) : ok(item);
    }
    if (method === 'POST') {
      const payload = { ...body };
      if (codeOf(payload) === undefined) payload['code'] = codeFor(resource, store.list(resource));
      return ok(store.create(resource, payload), 201);
    }
    if (method === 'PATCH' || method === 'PUT') {
      if (resource === 'settings' || code === undefined) {
        const first = store.list(resource)[0] as Record<string, unknown> | undefined;
        const updated = first ? store.update(resource, String(first['code'] ?? first['id']), body) : undefined;
        return updated === undefined ? fail(404, `${resource} no encontrado`) : ok(updated);
      }
      const updated = store.update(resource, code, body);
      return updated === undefined ? fail(404, `${resource}/${code} no encontrado`) : ok(updated);
    }
    if (method === 'DELETE' && code) {
      return store.remove(resource, code) ? ok(null, 204) : fail(404, `${resource}/${code} no encontrado`);
    }
    return fail(405, `Método ${method} no soportado para ${resource}`);
  };

  return from(store.ready).pipe(
    switchMap(() => timer(environment.mockApiLatencyMs)),
    switchMap(() => handle()),
  );
};

function ok(body: unknown, status = 200): Observable<HttpResponse<unknown>> {
  return of(new HttpResponse({ status, body }));
}

function activeSession(store: MockApiStore): Session | null {
  return (store.list('sessions') as Session[]).find((s) => s.status === 'active') ?? null;
}

function fromLegacySessionToUser(store: MockApiStore): User | null {
  const session = activeSession(store);
  if (!session) return null;
  const employee = store.get('employees', session.accountCode) as Record<string, unknown> | undefined;
  const account = store.get('accounts', session.accountCode) as Record<string, unknown> | undefined;
  if (!employee) return null;
  const role = store.get('roles', session.roleCode) as Record<string, unknown> | undefined;
  return {
    code: String(employee['code']),
    name: String(employee['fullName'] ?? ''),
    rol: String(role?.['name'] ?? 'Cajero'),
    email: employee['email'] as string | undefined,
    phone: employee['phone'] as string | undefined,
    branches: (employee['branchCodes'] ?? []) as string[],
    cuentaBloqueada: account?.['status'] === 'blocked',
    intentosFallidos: Number(account?.['failedAttempts'] ?? 0),
  };
}
