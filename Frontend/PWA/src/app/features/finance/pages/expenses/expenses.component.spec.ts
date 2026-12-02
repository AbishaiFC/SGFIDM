import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { GastosComponent } from './expenses.component';

describe('GastosComponent (FIN-03)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [GastosComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe renderizar el listado con la tabla P3', () => {
    const fixture = TestBed.createComponent(GastosComponent);
    fixture.detectChanges();
    const el = fixture.nativeElement as HTMLElement;

    expect(el.querySelector('h1')?.textContent).toContain('Gastos');
    expect(el.querySelector('sgfidm-p3-tabla-administrativa')).toBeTruthy();
  });

  it('debe navegar a registrar gasto (FIN-08)', () => {
    const fixture = TestBed.createComponent(GastosComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.registrar();
    expect(spy).toHaveBeenCalledWith(['/finance/expenses/registrar']);
  });
});


