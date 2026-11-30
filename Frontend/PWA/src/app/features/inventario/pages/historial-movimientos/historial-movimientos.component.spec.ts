import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { vi } from 'vitest';
import { HistorialMovimientosComponent } from './historial-movimientos.component';

describe('HistorialMovimientosComponent (INV-04 Solo)', () => {
  let fixture: ComponentFixture<HistorialMovimientosComponent>;
  let component: HistorialMovimientosComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [HistorialMovimientosComponent, FormsModule],
    }).compileComponents();

    fixture = TestBed.createComponent(HistorialMovimientosComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should render the canonical movements history', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Historial de movimientos');
    expect(text).toContain('284 movimientos · registros inmutables · orden descendente');
    expect(text).toContain('Exportar');
    expect(
      fixture.debugElement.nativeElement
        .querySelector('sgfidm-search-bar input')
        ?.getAttribute('placeholder'),
    ).toBe('Código, producto, empleado o nota');
    expect(text).toContain('MOV-381');
    expect(text).toContain('Entrada · Compra');
    expect(fixture.debugElement.nativeElement.querySelectorAll('tbody tr')).toHaveLength(6);
  });

  it('should filter by search and type', () => {
    component.busqueda.set('MOV-380');
    expect(component.filtrados().map((m) => m.codigo)).toEqual(['MOV-380']);
    component.busqueda.set('');
    component.tipo.set('Salida');
    expect(component.filtrados()).toHaveLength(2);
  });

  it('should open the movement form from the header', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.registrar();
    expect(spy).toHaveBeenCalledWith(['/inventario/movimientos/registrar']);
  });

  it('debe descargar y registrar la exportación (REP-07)', () => {
    const click = vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(() => {});
    localStorage.removeItem('sgfidm-exportaciones');
    component.exportar();
    fixture.detectChanges();
    expect(component.aviso()).toContain('REP-07');
    expect(component.aviso()).toContain('registrada en REP-06');
    expect(localStorage.getItem('sgfidm-exportaciones')).toContain('Historial de movimientos');
    localStorage.removeItem('sgfidm-exportaciones');
    click.mockRestore();
  });
});
