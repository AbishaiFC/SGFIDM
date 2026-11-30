import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { DetalleSucursalComponent } from './detalle-sucursal.component';

describe('DetalleSucursalComponent (SUC-03/05)', () => {
  let component: DetalleSucursalComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DetalleSucursalComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(DetalleSucursalComponent).componentInstance;
  });

  it('debe crear el componente con pestañas', () => {
    expect(component.tabs).toEqual(['Datos', 'Configuración']);
  });

  it('debe archivar la sucursal (SUC-06)', () => {
    component.confirmando.set('archivar');
    component.confirmar();
    expect(component.estado()).toBe('Archivada');
    expect(component.aviso()).toContain('SUC-06');
  });

  it('debe volver al listado', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/sucursales']);
  });
});
