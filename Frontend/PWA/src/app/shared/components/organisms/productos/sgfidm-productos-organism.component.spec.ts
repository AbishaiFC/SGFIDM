import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormsModule } from '@angular/forms';
import {
  ProductCatalogDto,
  SgfidmProductosOrganismComponent,
} from './sgfidm-productos-organism.component';

describe('SgfidmProductosOrganismComponent (PROD-01 Solo)', () => {
  let fixture: ComponentFixture<SgfidmProductosOrganismComponent>;
  let component: SgfidmProductosOrganismComponent;

  const products: ProductCatalogDto[] = [
    { id: 'P-018', code: 'PROD-018', barcode: '7501031310012', name: 'Café de altura', category: 'Café y té', salePrice: '$185.00', cost: '$92.00', stock: 12, status: 'activo' },
    { id: 'P-019', code: 'PROD-019', name: 'Grano de café', category: 'Café y té', salePrice: '$220.00', cost: '$118.00', stock: 3, lowStock: true, status: 'activo' },
    { id: 'P-031', code: 'PROD-031', name: 'Pan artesanal', category: 'Panadería', salePrice: '$48.00', stock: 2, lowStock: true, status: 'activo' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmProductosOrganismComponent, FormsModule],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmProductosOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('products', products);
    fixture.componentRef.setInput('total', 128);
    fixture.componentRef.setInput('totalActive', 114);
    fixture.componentRef.setInput('totalLowStock', 3);
    fixture.detectChanges();
  });

  it('should render the canonical catalog header, toolbar and table', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('128 productos · 114 activos · 3 con bajo stock');
    expect(text).toContain('Agregar producto');
    expect(
      fixture.debugElement.nativeElement
        .querySelector('sgfidm-search-bar input')
        ?.getAttribute('placeholder'),
    ).toBe('Buscar producto o código');
    expect(text).toContain('Producto');
    expect(text).toContain('Café de altura');
    expect(text).toContain('PROD-018');
    expect(text).toContain('Bajo stock');
  });

  it('should filter by search and status', () => {
    component.search.set('pan');
    expect(component.filtered().map((product) => product.name)).toEqual(['Pan artesanal']);
    component.search.set('');
    component.select('Solo bajo stock');
    expect(component.filtered().map((product) => product.name)).toEqual(['Grano de café', 'Pan artesanal']);
  });

  it('should emit the selected product on row click', () => {
    let selectedProduct: ProductCatalogDto | undefined;
    component.action.subscribe((product) => (selectedProduct = product));
    const row = fixture.debugElement.nativeElement.querySelector('tbody tr') as HTMLElement;
    row.click();
    expect(selectedProduct?.code).toBe('PROD-018');
  });

  it('should show EmptyState when nothing matches', () => {
    component.search.set('inexistente');
    fixture.detectChanges();
    expect(fixture.debugElement.nativeElement.querySelector('sgfidm-empty-state')).toBeTruthy();
  });
});
