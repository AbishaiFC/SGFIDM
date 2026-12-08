import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { RegistrarGastoComponent } from './register-expense.component';

describe('RegistrarGastoComponent (FIN-08 Solo)', () => {
  let fixture: ComponentFixture<RegistrarGastoComponent>;
  let component: RegistrarGastoComponent;

  beforeEach(async () => {
    localStorage.removeItem('sgfidm-cash-open');
    await TestBed.configureTestingModule({
      imports: [
        RegistrarGastoComponent,
        FormsModule,
        RouterTestingModule.withRoutes([{ path: 'dashboard', component: RegistrarGastoComponent }]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(RegistrarGastoComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  afterEach(() => {
    localStorage.removeItem('sgfidm-gastos');
    localStorage.removeItem('sgfidm-primer-gasto');
    localStorage.removeItem('sgfidm-cash-open');
  });

  it('should create and render the Figma expense drawer', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Registrar gasto');
    const inputs = fixture.debugElement.nativeElement.querySelectorAll('sgfidm-form-field input');
    expect(inputs[0].value).toContain('GAS-00049');
    expect(text).toContain('Monto ($) * (mayor a cero)');
    expect(text).toContain('Concepto * (obligatorio, máx. 120 caracteres)');
    expect(text).toContain('Categoría de gasto (opcional)');
    expect(text).toContain('Gestionar categorías');
    expect(text).toContain('Método de pago *');
    expect(text).toContain('Transferencia');
    expect(text).toContain('Referencia / ticket de comprobante (opcional)');
    expect(text).toContain('Mi business (solo lectura)');
    expect(text).toContain('Quién registra (solo lectura)');
    expect(text).toContain('Efectivo sin sesión');
  });

  it('should reject a non-positive amount', () => {
    component.monto.set('0');
    component.onRegistrar();
    expect(component.error()).toContain('mayor a cero');
  });

  it('should require a concept', () => {
    component.concepto.set('');
    component.onRegistrar();
    expect(component.error()).toContain('obligatorio');
  });

  it('should save an unlinked cash expense and complete INICIO-02', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.onRegistrar();

    const gastos = JSON.parse(localStorage.getItem('sgfidm-gastos') || '[]');
    expect(gastos).toHaveLength(1);
    expect(gastos[0].code).toBe('GAS-00049');
    expect(gastos[0].monto).toBe(650);
    expect(gastos[0].metodo).toBe('Efectivo');
    expect(gastos[0].vinculadocash).toBe(false);
    expect(localStorage.getItem('sgfidm-primer-gasto')).toBe('true');
    expect(spy).toHaveBeenCalledWith(['/dashboard']);
    spy.mockRestore();
  });

  it('should link a cash expense when a cash session is open', () => {
    localStorage.setItem('sgfidm-cash-open', '{}');
    const concash = TestBed.createComponent(RegistrarGastoComponent).componentInstance;
    expect(concash.cashOpen).toBe(true);
    expect(concash.sincash()).toBe(false);
    concash.onRegistrar();
    const gastos = JSON.parse(localStorage.getItem('sgfidm-gastos') || '[]');
    expect(gastos[0].vinculadocash).toBe(true);
  });

  it('should close the drawer back to the dashboard', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.cerrar();
    expect(spy).toHaveBeenCalledWith(['/dashboard']);
    spy.mockRestore();
  });
});

