import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { DetalleMovimientoComponent } from './detalle-movimiento.component';

describe('DetalleMovimientoComponent (FIN-09/10)', () => {
  let component: DetalleMovimientoComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DetalleMovimientoComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(DetalleMovimientoComponent).componentInstance;
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe anular el movimiento (FIN-10)', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.anular();
    expect(component.anulado()).toBe(true);
    expect(component.confirmando()).toBe(false);
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/finanzas/movimientos']);
  });
});
