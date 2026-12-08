import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { DetalleVentaComponent } from './sale-detail.component';

describe('DetalleVentaComponent (POS-06..11)', () => {
  let component: DetalleVentaComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DetalleVentaComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(DetalleVentaComponent).componentInstance;
  });

  it('debe crear el componente con el folio de la route', () => {
    expect(component).toBeTruthy();
    expect(component.folio).toBeTruthy();
  });

  it('debe cancelar la venta (POS-07)', () => {
    component.open('cancelar');
    expect(component.action()).toBe('cancelar');
    component.confirmar();
    expect(component.status()).toBe('Cancelada');
    expect(component.info()).toContain('POS-07');
  });

  it('debe registrar devolución y reembolso (POS-08/09)', () => {
    component.open('devolucion');
    component.confirmar();
    expect(component.info()).toContain('POS-08');
    component.open('reembolso');
    component.confirmar();
    expect(component.info()).toContain('POS-09');
  });

  it('debe marcar pendiente y volver al historial (POS-10)', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.open('pendiente');
    component.confirmar();
    expect(component.info()).toContain('POS-10');
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/pos/historial']);
  });
});

