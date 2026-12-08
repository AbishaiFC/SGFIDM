import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { AbrircashComponent } from './open-cash.component';

describe('AbrircashComponent (CAJ-02 Solo)', () => {
  let fixture: ComponentFixture<AbrircashComponent>;
  let component: AbrircashComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        AbrircashComponent,
        FormsModule,
        RouterTestingModule.withRoutes([{ path: 'cash', component: AbrircashComponent }]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(AbrircashComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  afterEach(() => localStorage.removeItem('sgfidm-cash-open'));

  it('should create and render the Figma opening form', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Abrir cash');
    expect(text).toContain('Inicia una nueva sesión de cash para habilitar ventas en efectivo en el POS');
    expect(text).toContain('data DE LA SESIÓN');
    const inputs = fixture.debugElement.nativeElement.querySelectorAll('sgfidm-form-field input');
    expect(inputs[0].value).toContain('Mi business');
    expect(inputs[1].value).toContain('Ana Martínez · Propietaria');
    expect(text).toContain('Fondo inicial en efectivo ($)');
    expect(text).toContain('Sugerido según tu último cierre: $1,500.00. Puedes cambiarlo.');
    expect(text).toContain('Notas de apertura');
    expect(text).toContain(`${component.notasLength} / 200`);
    expect(text).toContain('Cancelar');
  });

  it('should save the session and navigate to cash', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.onAbrir();

    const guardado = JSON.parse(localStorage.getItem('sgfidm-cash-open') || '{}');
    expect(guardado.fondo).toBe(1500);
    expect(spy).toHaveBeenCalledWith(['/cash']);
    spy.mockRestore();
  });

  it('should reject an invalid initial amount', () => {
    component.fondo = 'abc';
    component.onAbrir();
    expect(component.error()).toContain('fondo inicial válido');
  });

  it('should cancel back to cash', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.onCancelar();
    expect(spy).toHaveBeenCalledWith(['/cash']);
    spy.mockRestore();
  });
});


