import { ComponentFixture, TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { TerminalBlockedComponent } from './terminal-blocked.component';

describe('TerminalBlockedComponent (AUTH-16)', () => {
  let fixture: ComponentFixture<TerminalBlockedComponent>;
  let component: TerminalBlockedComponent;

  beforeEach(async () => {
    localStorage.setItem('sgfidm-pin', '123456');
    await TestBed.configureTestingModule({
      imports: [
        TerminalBlockedComponent,
        RouterTestingModule.withRoutes([
          { path: 'pos', component: TerminalBlockedComponent },
          { path: 'auth/employee/login', component: TerminalBlockedComponent },
        ]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(TerminalBlockedComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  afterEach(() => localStorage.removeItem('sgfidm-pin'));

  it('should create and render the blocking screen', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Terminal bloqueada');
    expect(text).toContain('Tu sesión, tu caja y tu carrito siguen protegidos.');
    expect(text).toContain('Intentos fallidos: 0 de 5');
    expect(text).toContain('Desbloquear terminal');
    expect(text).toContain('Usar contraseña completa');
  });

  it('should unlock with the configured PIN and return to POS', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.currentPin.set('123456');
    component.onUnlock();
    expect(spy).toHaveBeenCalledWith(['/pos']);
    spy.mockRestore();
  });

  it('should count failed attempts and lock after five', () => {
    for (let i = 0; i < 5; i++) {
      component.currentPin.set('000000');
      component.onUnlock();
    }
    expect(component.attempts()).toBe(5);
    expect(component.locked()).toBe(true);
    expect(component.errorMessage()).toContain('5 intentos fallidos');
  });

  it('should request full authentication when no PIN is configured', () => {
    localStorage.removeItem('sgfidm-pin');
    const componente = TestBed.createComponent(TerminalBlockedComponent).componentInstance;
    expect(componente.pinConfigured).toBe(false);
  });

  it('should navigate to employee login for full authentication', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.onReauthenticate();
    expect(spy).toHaveBeenCalledWith(['/auth/employee/login']);
    spy.mockRestore();
  });
});