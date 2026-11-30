import { TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { ResumenFinancieroComponent } from './resumen-financiero.component';

describe('ResumenFinancieroComponent (FIN-01 Solo)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        ResumenFinancieroComponent,
        RouterTestingModule.withRoutes([
          { path: 'finanzas/gastos/registrar', component: ResumenFinancieroComponent },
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
    expect(spy).toHaveBeenCalledWith(['/finanzas/gastos/registrar']);
    spy.mockRestore();
  });

  it('should navigate to the implemented FIN-02..07 destinations', () => {
    const fixture = TestBed.createComponent(ResumenFinancieroComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigateByUrl').mockResolvedValue(true);

    fixture.componentInstance.ir('/finanzas/movimientos');
    fixture.componentInstance.ir('/finanzas/analisis');
    fixture.componentInstance.ir('/finanzas/categorias');
    fixture.componentInstance.ir('/finanzas/ingresos/registrar');

    expect(spy).toHaveBeenCalledWith('/finanzas/movimientos');
    expect(spy).toHaveBeenCalledWith('/finanzas/analisis');
    expect(spy).toHaveBeenCalledWith('/finanzas/categorias');
    expect(spy).toHaveBeenCalledWith('/finanzas/ingresos/registrar');
    spy.mockRestore();
  });
});
