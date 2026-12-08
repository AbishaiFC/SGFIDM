import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { DetallebranchComponent } from './branch-detail.component';

describe('DetallebranchComponent (SUC-03/05)', () => {
  let component: DetallebranchComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DetallebranchComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(DetallebranchComponent).componentInstance;
  });

  it('debe crear el componente con pestañas', () => {
    expect(component.tabs).toEqual(['data', 'Configuración']);
  });

  it('debe archive la branch (SUC-06)', () => {
    component.confirmando.set('archive');
    component.confirmar();
    expect(component.status()).toBe('Archivada');
    expect(component.info()).toContain('SUC-06');
  });

  it('debe volver al listado', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/branches']);
  });
});


