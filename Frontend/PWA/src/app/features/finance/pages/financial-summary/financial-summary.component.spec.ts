import { TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { ResumenFinancieroComponent } from './financial-summary.component';

describe('ResumenFinancieroComponent (FIN-01 Solo)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        ResumenFinancieroComponent,
        RouterTestingModule.withRoutes([
          { path: 'finanzas/expenses/registrar', component: ResumenFinancieroComponent },
        ]),
      ],
    }).compileComponents();
  });

  it('should compose the canonical organism', () => {
    const fixture = TestBed.createComponent(ResumenFinancieroComponent);
    fixture.detectChanges();
    expect(fixture.debugElement.nativeElement.querySelector('sgfidm-finanzas-organism')).toBeTruthy();
  });

  it('should open the registrar gasto drawer', () => {
    const fixture = TestBed.createComponent(ResumenFinancieroComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.registrarGasto();
    expect(spy).toHaveBeenCalledWith(['/finance/expenses/registrar']);
    spy.mockRestore();
  });

  it('should navigate to the implemented FIN-02..07 destinations', () => {
    const fixture = TestBed.createComponent(ResumenFinancieroComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigateByUrl').mockResolvedValue(true);

    fixture.componentInstance.ir('/finance/movimientos');
    fixture.componentInstance.ir('/finance/analisis');
    fixture.componentInstance.ir('/finance/categories');
    fixture.componentInstance.ir('/finance/income/registrar');

    expect(spy).toHaveBeenCalledWith('/finance/movimientos');
    expect(spy).toHaveBeenCalledWith('/finance/analisis');
    expect(spy).toHaveBeenCalledWith('/finance/categories');
    expect(spy).toHaveBeenCalledWith('/finance/income/registrar');
    spy.mockRestore();
  });
});


