import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { SucursalesComponent } from './sucursales.component';

describe('SucursalesComponent (SUC-01)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SucursalesComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe listar sucursales', () => {
    const fixture = TestBed.createComponent(SucursalesComponent);
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).querySelector('h1')?.textContent).toContain('Sucursales');
  });

  it('debe navegar a detalle, registro y selección', () => {
    const fixture = TestBed.createComponent(SucursalesComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.ver('SUC-001');
    expect(spy).toHaveBeenCalledWith(['/sucursales', 'SUC-001']);
    fixture.componentInstance.registrar();
    expect(spy).toHaveBeenCalledWith(['/sucursales/registrar']);
    fixture.componentInstance.seleccionar();
    expect(spy).toHaveBeenCalledWith(['/dashboard/select-branch']);
  });
});
