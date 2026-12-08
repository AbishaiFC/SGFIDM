import { TestBed } from '@angular/core/testing';
import {
  ActivatedRouteSnapshot,
  provideRouter,
  RouterStateSnapshot,
  UrlTree,
} from '@angular/router';
import { soloModeGuard } from './dashboard.guards';

describe('soloModeGuard (P0-2)', () => {
  const route = {} as ActivatedRouteSnapshot;
  const status = {} as RouterStateSnapshot;

  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideRouter([])] });
    localStorage.removeItem('sgfidm-business');
  });

  afterEach(() => localStorage.removeItem('sgfidm-business'));

  const ejecutar = () => TestBed.runInInjectionContext(() => soloModeGuard(route, status));

  it('redirige a Configuración en mode Solo', () => {
    localStorage.setItem('sgfidm-business', JSON.stringify({ name: 'Mi business', mode: 'solo' }));
    const result = ejecutar();
    expect(result).toBeInstanceOf(UrlTree);
    expect((result as UrlTree).toString()).toBe('/dashboard/settings');
  });

  it('permite el selector en los modos con branches o employees', () => {
    for (const mode of ['employees', 'branches']) {
      localStorage.setItem('sgfidm-business', JSON.stringify({ mode }));
      expect(ejecutar()).toBe(true);
    }
  });

  it('aplica el mode más restrictivo si no hay configuración', () => {
    const result = ejecutar();
    expect(result).toBeInstanceOf(UrlTree);
  });
});

