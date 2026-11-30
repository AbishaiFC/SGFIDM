import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { HistorialVentasComponent } from './historial-ventas.component';

describe('HistorialVentasComponent (POS-05)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [HistorialVentasComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe renderizar la tabla de ventas', () => {
    const fixture = TestBed.createComponent(HistorialVentasComponent);
    fixture.detectChanges();
    const el = fixture.nativeElement as HTMLElement;
    expect(el.querySelector('h1')?.textContent).toContain('Historial de ventas');
    expect(el.querySelector('sgfidm-p3-tabla-administrativa')).toBeTruthy();
  });

  it('debe abrir el detalle de una venta (POS-06)', () => {
    const fixture = TestBed.createComponent(HistorialVentasComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.ver('VTA-1043');
    expect(spy).toHaveBeenCalledWith(['/pos/ventas', 'VTA-1043']);
  });
});
