import { ComponentFixture, TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { BienvenidaConfiguracionComponent } from './welcome-config.component';

describe('BienvenidaConfiguracionComponent (INICIO-01)', () => {
  let fixture: ComponentFixture<BienvenidaConfiguracionComponent>;
  let component: BienvenidaConfiguracionComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        BienvenidaConfiguracionComponent,
        RouterTestingModule.withRoutes([{ path: 'inicio/first-steps', component: BienvenidaConfiguracionComponent }]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(BienvenidaConfiguracionComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  afterEach(() => localStorage.removeItem('sgfidm-business'));

  it('should create and render the Figma configuration form', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Configura tu negocio');
    expect(text).toContain('Define lo mínimo para operar.');
    expect(text).toContain('Nombre del negocio');
    expect(text).toContain('Obligatorio · máximo 60 caracteres.');
    expect(text).toContain('Moneda del negocio');
    expect(text).toContain('Detectada por tu región.');
    expect(text).toContain('Modo de operación');
    expect(text).toContain('Trabajo Solo');
    expect(text).toContain('Tengo Empleados');
    expect(text).toContain('Tengo Sucursales');
    expect(text).toContain('Omitir por ahora');
    expect(text).toContain('Guardar y continuar');
  });

  it('should reject an empty business name', () => {
    component.onSave();
    expect(component.errorname()).toContain('vacío o supera los 60 caracteres');
    expect(component.isValidName).toBe(false);
  });

  it('should save the business with the selected mode and implicit SUC-001', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.name = 'Café Aurora';
    component.selectMode('employees');
    component.onSave();

    expect(spy).toHaveBeenCalledWith(['/home/first-steps']);
    const guardado = JSON.parse(localStorage.getItem('sgfidm-business') || '{}');
    expect(guardado.name).toBe('Café Aurora');
    expect(guardado.mode).toBe('employees');
    expect(guardado.activeBranch).toBe('SUC-001');
    spy.mockRestore();
  });

  it('should apply defaults when skipping the configuration', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.onOmitir();

    const guardado = JSON.parse(localStorage.getItem('sgfidm-business') || '{}');
    expect(guardado.name).toBe('Mi business');
    expect(guardado.mode).toBe('solo');
    expect(spy).toHaveBeenCalledWith(['/home/first-steps']);
    spy.mockRestore();
  });
});


