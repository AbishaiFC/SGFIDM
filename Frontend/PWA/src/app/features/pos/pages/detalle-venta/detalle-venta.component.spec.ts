import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { DetalleVentaComponent } from './detalle-venta.component';

describe('DetalleVentaComponent (POS-06..11)', () => {
  let component: DetalleVentaComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DetalleVentaComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(DetalleVentaComponent).componentInstance;
  });

  it('debe crear el componente con el folio de la ruta', () => {
    expect(component).toBeTruthy();
    expect(component.folio).toBeTruthy();
  });

  it('debe cancelar la venta (POS-07)', () => {
    component.abrir('cancelar');
    expect(component.accion()).toBe('cancelar');
    component.confirmar();
    expect(component.estado()).toBe('Cancelada');
    expect(component.aviso()).toContain('POS-07');
  });

  it('debe registrar devolución y reembolso (POS-08/09)', () => {
    component.abrir('devolucion');
    component.confirmar();
    expect(component.aviso()).toContain('POS-08');
    component.abrir('reembolso');
    component.confirmar();
    expect(component.aviso()).toContain('POS-09');
  });

  it('debe marcar pendiente y volver al historial (POS-10)', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.abrir('pendiente');
    component.confirmar();
    expect(component.aviso()).toContain('POS-10');
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/pos/historial']);
  });
});
