import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { ResumenCierreComponent } from './closing-summary.component';

describe('ResumenCierreComponent (CAJ-06)', () => {
  let component: ResumenCierreComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ResumenCierreComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(ResumenCierreComponent).componentInstance;
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe volver al detail de sesión', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/cash/Sessiones', component.code]);
  });

  it('debe volver a reports', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.aReportes();
    expect(spy).toHaveBeenCalledWith(['/reports/cash']);
  });
});


