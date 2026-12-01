import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';
import {
  InventoryProductDto,
  SgfidmInventarioOrganismComponent,
} from './sgfidm-inventario-organism.component';

describe('SgfidmInventarioOrganismComponent (INV-01 Solo)', () => {
  let fixture: ComponentFixture<SgfidmInventarioOrganismComponent>;
  let component: SgfidmInventarioOrganismComponent;

  const products: InventoryProductDto[] = [
    { id: 'P-001', code: 'PROD-018', barcode: '7501031310012', name: 'Café de altura', category: 'Café y té', cost: '$120.00', price: '$185.00', stock: 12, criticalStock: 5, status: 'Con stock' },
    { id: 'P-002', code: 'PROD-019', barcode: '7501031310013', name: 'Grano de café', category: 'Café y té', cost: '$150.00', price: '$220.00', stock: 3, criticalStock: 8, status: 'Bajo stock' },
    { id: 'P-003', code: 'PROD-022', name: 'Taza térmica', category: 'Accesorios', cost: '$170.00', price: '$249.00', stock: 0, criticalStock: 2, status: 'Agotado' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmInventarioOrganismComponent, FormsModule],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmInventarioOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('products', products);
    fixture.componentRef.setInput('total', 58);
    fixture.componentRef.setInput('totalLowStock', 6);
    fixture.componentRef.setInput('totalOutOfStock', 2);
    fixture.detectChanges();
  });

  it('should render the canonical header, toolbar and table', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('58 productos · 6 con bajo stock · 2 agotados');
    expect(text).toContain('Registrar movimiento');
    expect(
      fixture.debugElement.nativeElement.querySelector('sgfidm-search-bar input')?.getAttribute('placeholder'),
    ).toBe('Código o nombre del producto');
    expect(text).toContain('Producto');
    expect(text).toContain('PROD-018');
    expect(text).toContain('Café de altura');
    expect(text).toContain('Bajo stock');
    expect(text).toContain('Los productos archivados no aparecen en este listado.');
  });

  it('should filter by search text and by status', () => {
    component.search.set('taza');
    expect(component.filtered().map((product) => product.name)).toEqual(['Taza térmica']);
    component.search.set('');
    component.selectFilter('Bajo stock');
    expect(component.filtered().map((product) => product.name)).toEqual(['Grano de café']);
  });

  it('should paginate at six rows per page', () => {
    expect(component.itemsPerPage).toBe(6);
    expect(component.totalPages()).toBe(1);
    expect(component.range()).toContain('1–3');
  });

  it('should emit the selected product on row click', () => {
    let selectedProduct: InventoryProductDto | undefined;
    component.action.subscribe((product) => (selectedProduct = product));
    const row = fixture.debugElement.nativeElement.querySelector(
      '.sgfidm-inventario-organism__fila',
    ) as HTMLElement;
    row.click();
    expect(selectedProduct?.id).toBe('P-001');
  });

  it('should show EmptyState when no products', () => {
    fixture.componentRef.setInput('products', []);
    fixture.detectChanges();
    expect(fixture.debugElement.nativeElement.querySelector('sgfidm-empty-state')).toBeTruthy();
  });
});
