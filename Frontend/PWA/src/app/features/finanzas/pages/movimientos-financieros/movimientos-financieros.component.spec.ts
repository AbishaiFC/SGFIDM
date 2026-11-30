import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { MovimientosFinancierosComponent } from './movimientos-financieros.component';

describe('MovimientosFinancierosComponent (FIN-05)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [MovimientosFinancierosComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe renderizar la tabla de movimientos', () => {
    const fixture = TestBed.createComponent(MovimientosFinancierosComponent);
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).querySelector('h1')?.textContent).toContain('Movimientos financieros');
  });

  it('debe navegar al detalle de un movimiento (FIN-09)', () => {
    const fixture = TestBed.createComponent(MovimientosFinancierosComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.ver('VTA-00231');
    expect(spy).toHaveBeenCalledWith(['/finanzas/movimientos', 'VTA-00231']);
  });
});
