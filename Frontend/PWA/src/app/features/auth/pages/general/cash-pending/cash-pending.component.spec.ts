import { ComponentFixture, TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { CashPendingComponent } from './cash-pending.component';

describe('CashPendingComponent (AUTH-14)', () => {
  let fixture: ComponentFixture<CashPendingComponent>;
  let component: CashPendingComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        CashPendingComponent,
        RouterTestingModule.withRoutes([
          { path: 'dashboard/select-branch', component: CashPendingComponent },
          { path: 'cash', component: CashPendingComponent },
        ]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(CashPendingComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create and render the blocking screen data', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Recupera tu caja pendiente');
    expect(text).toContain('CAJ-002');
    expect(text).toContain('Huérfana');
    expect(text).toContain('Mi negocio');
    expect(text).toContain('Hoy, 08:30 a. m.');
    expect(text).toContain('Venta POS-104 · hoy 09:41');
    expect(text).toContain('Recuperar mi caja');
    expect(text).toContain('Realizar arqueo y cierre');
    expect(text).toContain('Solicitar intervención del propietario');
  });

  it('should go to branch selection when recovering the same cash register', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.onRecovery();
    expect(spy).toHaveBeenCalledWith(['/dashboard/select-branch']);
    spy.mockRestore();
  });

  it('should go to cash to perform the count and closing', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.onCountAndClose();
    expect(spy).toHaveBeenCalledWith(['/cash']);
    spy.mockRestore();
  });

  it('should acknowledge the intervention request without closing the cash register', () => {
    component.onRequestIntervention();
    fixture.detectChanges();
    expect(component.requestSent()).toBe(true);
    expect(fixture.debugElement.nativeElement.textContent).toContain('Solicitud enviada al propietario');
  });
});