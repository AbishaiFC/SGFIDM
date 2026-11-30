import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { IngresosComponent } from './ingresos.component';

describe('IngresosComponent (FIN-02)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [IngresosComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe renderizar el listado con la tabla P3', () => {
    const fixture = TestBed.createComponent(IngresosComponent);
    fixture.detectChanges();
    const el = fixture.nativeElement as HTMLElement;
    expect(el.querySelector('h1')?.textContent).toContain('Ingresos');
    expect(el.querySelector('sgfidm-p3-tabla-administrativa')).toBeTruthy();
  });

  it('debe navegar a registrar ingreso (FIN-07)', () => {
    const fixture = TestBed.createComponent(IngresosComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.registrar();
    expect(spy).toHaveBeenCalledWith(['/finanzas/ingresos/registrar']);
  });
});
