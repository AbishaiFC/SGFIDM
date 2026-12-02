import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { EmpleadosComponent } from './employees.component';

describe('EmpleadosComponent (EMP-01)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [EmpleadosComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe listar empleados', () => {
    const fixture = TestBed.createComponent(EmpleadosComponent);
    fixture.detectChanges();
    const el = fixture.nativeElement as HTMLElement;
    expect(el.querySelector('h1')?.textContent).toContain('Empleados');
    expect(el.querySelector('sgfidm-p3-tabla-administrativa')).toBeTruthy();
  });

  it('debe navegar a registrar, roles y detalle', () => {
    const fixture = TestBed.createComponent(EmpleadosComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.registrar();
    expect(spy).toHaveBeenCalledWith(['/employees/registrar']);
    fixture.componentInstance.roles();
    expect(spy).toHaveBeenCalledWith(['/employees/roles']);
    fixture.componentInstance.ver('EMP-003');
    expect(spy).toHaveBeenCalledWith(['/employees', 'EMP-003']);
  });
});


