import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { DetalleNotificacionComponent } from './detalle-notificacion.component';

describe('DetalleNotificacionComponent (NOT-02)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DetalleNotificacionComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe crear el componente', () => {
    const fixture = TestBed.createComponent(DetalleNotificacionComponent);
    fixture.detectChanges();
    expect(fixture.componentInstance.id).toBeTruthy();
  });

  it('debe volver al centro de notificaciones', () => {
    const fixture = TestBed.createComponent(DetalleNotificacionComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.volver();
    expect(spy).toHaveBeenCalledWith(['/notificaciones']);
  });
});
