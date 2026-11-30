import { ComponentFixture, TestBed } from '@angular/core/testing';
import { vi } from 'vitest';
import { TableColumn, TableRow, SgfidmTableComponent } from './sgfidm-table.component';

describe('SgfidmTableComponent (DS canonico)', () => {
  let fixture: ComponentFixture<SgfidmTableComponent>;
  let component: SgfidmTableComponent;

  const columnas: TableColumn[] = [
    { key: 'nombre', header: 'Producto', sortable: true },
    { key: 'importe', header: 'Importe', align: 'right' },
  ];
  const filas: TableRow[] = [
    { id: '1', nombre: 'Café de altura', importe: '$185.00' },
    { id: '2', nombre: 'Grano de café', importe: '$220.00' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmTableComponent],
    }).compileComponents();
    fixture = TestBed.createComponent(SgfidmTableComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('columns', columnas);
    fixture.componentRef.setInput('rows', filas);
    fixture.componentRef.setInput('ariaLabel', 'Productos');
    fixture.detectChanges();
  });

  it('debe renderizar encabezados, caption y filas', () => {
    const el = fixture.nativeElement as HTMLElement;
    expect(el.querySelector('caption')?.textContent).toContain('Productos');
    expect(el.querySelectorAll('thead th').length).toBe(2);
    expect(el.querySelectorAll('tbody tr').length).toBe(2);
    expect(el.querySelector('tbody td')?.textContent).toContain('Café de altura');
  });

  it('debe emitir orden y marcar aria-sort', () => {
    const spy = vi.spyOn(component.sortChange, 'emit');
    (fixture.nativeElement as HTMLElement).querySelector('thead th')?.dispatchEvent(new MouseEvent('click'));
    expect(spy).toHaveBeenCalledWith('nombre');
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).querySelector('thead th')?.getAttribute('aria-sort')).toBe('ascending');
  });

  it('debe emitir la fila al pulsarla si es interactiva', () => {
    const spy = vi.spyOn(component.rowClick, 'emit');
    fixture.componentRef.setInput('interactive', true);
    fixture.detectChanges();
    (fixture.nativeElement as HTMLElement).querySelector('tbody tr')?.dispatchEvent(new MouseEvent('click'));
    expect(spy).toHaveBeenCalledWith(filas[0]);
  });

  it('debe mostrar el estado vacio', () => {
    fixture.componentRef.setInput('rows', []);
    fixture.componentRef.setInput('emptyMessage', 'Sin productos');
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).textContent).toContain('Sin productos');
  });

  it('debe aplicar la densidad comfortable', () => {
    fixture.componentRef.setInput('density', 'comfortable');
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).querySelector('.sgfidm-table--comfortable')).toBeTruthy();
  });
});
