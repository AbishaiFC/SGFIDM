import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';
import {
  SgfidmInventarioOrganismComponent,
  ProductoInventarioDto,
} from './sgfidm-inventory-organism.component';

describe('SgfidmInventarioOrganismComponent (INV-01 Solo)', () => {
  let fixture: ComponentFixture<SgfidmInventarioOrganismComponent>;
  let component: SgfidmInventarioOrganismComponent;

  const productos: ProductoInventarioDto[] = [
    { id: 'P-001', code: 'PROD-018', codeBarras: '7501031310012', name: 'Café de altura', categoria: 'Café y té', costo: '$120.00', precio: '$185.00', stock: 12, stockCritico: 5, status: 'Con stock' },
    { id: 'P-002', code: 'PROD-019', codeBarras: '7501031310013', name: 'Grano de café', categoria: 'Café y té', costo: '$150.00', precio: '$220.00', stock: 3, stockCritico: 8, status: 'Bajo stock' },
    { id: 'P-003', code: 'PROD-022', name: 'Taza térmica', categoria: 'Accesorios', costo: '$170.00', precio: '$249.00', stock: 0, stockCritico: 2, status: 'Agotado' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmInventarioOrganismComponent, FormsModule],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmInventarioOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('productos', productos);
    fixture.componentRef.setInput('totalGeneral', 58);
    fixture.componentRef.setInput('totalBajoStock', 6);
    fixture.componentRef.setInput('totalAgotados', 2);
    fixture.detectChanges();
  });

  it('should render the canonical header, toolbar and table', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('Inventario');
    expect(text).toContain('58 productos · 6 con bajo stock · 2 agotados');
    expect(text).toContain('Registrar movimiento');
    expect(
      fixture.debugElement.nativeElement.querySelector('sgfidm-search-bar input')?.getAttribute('placeholder'),
    ).toBe('Código o name del producto');
    expect(text).toContain('PRODUCTO');
    expect(text).toContain('PROD-018');
    expect(text).toContain('Café de altura');
    expect(text).toContain('Bajo stock');
    expect(text).toContain('Los productos archivados no aparecen en este listado.');
  });

  it('should filter by search text and by status', () => {
    component.busqueda.set('taza');
    expect(component.filtrados().map((p) => p.name)).toEqual(['Taza térmica']);
    component.busqueda.set('');
    component.selectFilter('Bajo stock');
    expect(component.filtrados().map((p) => p.name)).toEqual(['Grano de café']);
  });

  it('should paginate at six rows per page', () => {
    expect(component.porPagina).toBe(6);
    expect(component.totalPaginas()).toBe(1);
    expect(component.rango()).toContain('1–3');
  });

  it('should emit action on row click', () => {
    let emitido: ProductoInventarioDto | undefined;
    component.action.subscribe((p) => (emitido = p));
    const fila = fixture.debugElement.nativeElement.querySelector(
      '.sgfidm-inventario-organism__fila',
    ) as HTMLElement;
    fila.click();
    expect(emitido?.id).toBe('P-001');
  });

  it('should show EmptyState when no products (decisión B12)', () => {
    fixture.componentRef.setInput('productos', []);
    fixture.detectChanges();
    expect(fixture.debugElement.nativeElement.querySelector('sgfidm-empty-state')).toBeTruthy();
  });
});

