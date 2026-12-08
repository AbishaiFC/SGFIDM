import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { SessionDetalleComponent } from './session-detail.component';

describe('SessionDetalleComponent (CAJ-08)', () => {
  let component: SessionDetalleComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SessionDetalleComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(SessionDetalleComponent).componentInstance;
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe navegar al resumen de cierre (CAJ-06)', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.verResumen();
    expect(spy).toHaveBeenCalledWith(['/reports/cash', component.code]);
  });
});


