import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { CerrarcashComponent } from './close-cash.component';

describe('CerrarcashComponent (CAJ-03 Solo)', () => {
  let fixture: ComponentFixture<CerrarcashComponent>;
  let component: CerrarcashComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        CerrarcashComponent,
        FormsModule,
        RouterTestingModule.withRoutes([{ path: 'cash', component: CerrarcashComponent }]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(CerrarcashComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  afterEach(() => {
    localStorage.removeItem('sgfidm-cash-cerrada');
    localStorage.removeItem('sgfidm-cash-open');
  });

  it('should create and render the Figma closing form', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Cerrar cash — CAJ-002');
    expect(text).toContain('RESUMEN CALCULADO POR EL SISTEMA (SOLO LECTURA)');
    expect(text).toContain('TOTAL EFECTIVO ESPERADO EN cash');
    expect(text).toContain('$4,820.00');
    expect(text).toContain('CONTEO DEL EFECTIVO FÍSICO (ARQUEO)');
    expect(text).toContain('cash cuadrada');
    expect(text).toContain('Cerrar cash definitivamente');
  });

  it('should compute the difference from the counted cash', () => {
    component.contado.set('4,870.00');
    expect(component.diferencia()).toBe(50);
    expect(component.esCuadrada).toBe(false);
  });

  it('should require the confirmation before closing', () => {
    component.onCerrar();
    expect(component.error()).toContain('Debes confirmar el conteo');
  });

  it('should bind the confirmation checkbox to the closure form', () => {
    const checkbox = fixture.nativeElement.querySelector(
      'sgfidm-checkbox input[type="checkbox"]',
    ) as HTMLInputElement;

    checkbox.click();
    fixture.detectChanges();

    expect(component.confirmado).toBe(true);
  });

  it('should save the closure and return to cash', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.confirmado = true;
    component.onCerrar();

    const guardado = JSON.parse(localStorage.getItem('sgfidm-cash-cerrada') || '{}');
    expect(guardado.diferencia).toBe(0);
    expect(spy).toHaveBeenCalledWith(['/cash']);
    spy.mockRestore();
  });
});


