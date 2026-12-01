import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import {
  ProductCatalogDto,
  SgfidmProductosOrganismComponent,
} from '../../../../shared/components/organisms/productos/sgfidm-productos-organism.component';

/**
 * PROD-01 — Catálogo de productos en modo Solo.
 * Compone el organismo del sistema de diseño con datos mock del catálogo global.
 */
@Component({
  standalone: true,
  imports: [SgfidmProductosOrganismComponent],
  selector: 'sgfidm-productos',
  template: `
    <sgfidm-productos-organism
      [products]="products"
      [total]="128"
      [totalActive]="114"
      [totalLowStock]="3"
      (action)="openProduct($event)"
      (addProduct)="addProduct()"
      (categories)="openCategories()"
    />
    @if (notice()) {
      <p class="productos-page__aviso" role="status">{{ notice() }}</p>
    }
  `,
  styles: `
    .productos-page__aviso {
      margin: 12px 0 0;
      font-size: 11px;
      color: var(--sgfidm-color-warning, #9a6b14);
      font-family: var(--sgfidm-font-family);
    }
  `,
})
export class ProductosComponent {
  private readonly router = inject(Router);

  readonly notice = signal('');

  readonly products: ProductCatalogDto[] = [
    { id: 'P-018', code: 'PROD-018', barcode: productoMock('PROD-018').codigoBarras, name: productoMock('PROD-018').nombre, category: productoMock('PROD-018').categoria, salePrice: '$185.00', cost: '$92.00', stock: productoMock('PROD-018').existencias, status: 'activo' },
    { id: 'P-019', code: 'PROD-019', barcode: productoMock('PROD-019').codigoBarras, name: productoMock('PROD-019').nombre, category: productoMock('PROD-019').categoria, salePrice: '$220.00', cost: '$118.00', stock: productoMock('PROD-019').existencias, lowStock: true, status: 'activo' },
    { id: 'P-022', code: 'PROD-022', barcode: productoMock('PROD-022').codigoBarras, name: productoMock('PROD-022').nombre, category: productoMock('PROD-022').categoria, salePrice: '$249.00', cost: '$140.00', stock: productoMock('PROD-022').existencias, lowStock: true, status: 'activo' },
    { id: 'P-031', code: 'PROD-031', name: productoMock('PROD-031').nombre, category: productoMock('PROD-031').categoria, salePrice: '$48.00', stock: productoMock('PROD-031').existencias, lowStock: true, status: 'activo' },
    { id: 'P-020', code: 'PROD-020', name: 'Café soluble', category: 'Café y té', salePrice: '$150.00', cost: '$98.00', stock: 18, status: 'activo' },
    { id: 'P-032', code: 'PROD-032', name: 'Pan de caja', category: 'Panadería', salePrice: '$38.00', cost: '$25.00', stock: 24, status: 'activo' },
  ];

  addProduct(): void {
    this.router.navigate(['/productos/registrar']);
  }

  openCategories(): void {
    this.notice.set('');
    this.router.navigate(['/productos/categorias']);
  }

  openProduct(product: ProductCatalogDto): void {
    this.router.navigate(['/productos', product.code]);
  }
}
