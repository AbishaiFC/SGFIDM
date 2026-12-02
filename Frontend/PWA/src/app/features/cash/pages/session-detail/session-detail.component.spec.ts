import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { SesionDetalleComponent } from './session-detail.component';

describe('SesionDetalleComponent (CAJ-08)', () => {
  let component: SesionDetalleComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SesionDetalleComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(SesionDetalleComponent).componentInstance;
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe navegar al resumen de cierre (CAJ-06)', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.verResumen();
    expect(spy).toHaveBeenCalledWith(['/reports/cash', component.codigo]);
  });
});


