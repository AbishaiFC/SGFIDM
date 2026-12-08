import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { DetalleEmpleadoComponent } from './employee-detail.component';

describe('DetalleEmpleadoComponent (EMP-03/05)', () => {
  let component: DetalleEmpleadoComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DetalleEmpleadoComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(DetalleEmpleadoComponent).componentInstance;
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
    expect(component.tabs).toHaveLength(3);
  });

  it('debe archive al employee (EMP-08)', () => {
    component.confirmando.set('archive');
    component.confirmar();
    expect(component.status()).toBe('Archivado');
    expect(component.info()).toContain('EMP-08');
  });

  it('debe ejecutar una acción administrativa (EMP-12)', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.ejecutar('Revocar Sessiones');
    expect(component.info()).toContain('EMP-12');
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/employees']);
  });
});


