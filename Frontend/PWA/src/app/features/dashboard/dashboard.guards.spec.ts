import { TestBed } from '@angular/core/testing';
import {
  ActivatedRouteSnapshot,
  provideRouter,
  RouterStateSnapshot,
  UrlTree,
} from '@angular/router';
import { soloModeGuard } from './dashboard.guards';

describe('soloModeGuard (P0-2)', () => {
  const ruta = {} as ActivatedRouteSnapshot;
  const estado = {} as RouterStateSnapshot;

  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideRouter([])] });
    localStorage.removeItem('sgfidm-negocio');
  });

  afterEach(() => localStorage.removeItem('sgfidm-negocio'));

  const ejecutar = () => TestBed.runInInjectionContext(() => soloModeGuard(ruta, estado));

  it('redirige a Configuración en modo Solo', () => {
    localStorage.setItem('sgfidm-negocio', JSON.stringify({ nombre: 'Mi negocio', modo: 'solo' }));
    const resultado = ejecutar();
    expect(resultado).toBeInstanceOf(UrlTree);
    expect((resultado as UrlTree).toString()).toBe('/dashboard/configuracion');
  });

  it('permite el selector en los modos con sucursales o empleados', () => {
    for (const modo of ['empleados', 'sucursales']) {
      localStorage.setItem('sgfidm-negocio', JSON.stringify({ modo }));
      expect(ejecutar()).toBe(true);
    }
  });

  it('aplica el modo más restrictivo si no hay configuración', () => {
    const resultado = ejecutar();
    expect(resultado).toBeInstanceOf(UrlTree);
  });
});
