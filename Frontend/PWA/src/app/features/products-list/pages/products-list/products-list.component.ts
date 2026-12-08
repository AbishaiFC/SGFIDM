import { Component, inject, signal } from '@angular/core';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { Router } from '@angular/router';
import {
  SgfidmProductosOrganismComponent,
  ProductoCatalogDto,
} from '../../../../shared/components/organisms/products-list/sgfidm-products-organism.component';

/**
 * PROD-01 — Productos: Catálogo (Módulo 04), mode Solo.
 * Compone el organismo canónico del DS con data mock del catálogo global.
 *
 * PROD-03/04/05/06 (detail, edición, categorías y archivado) enlazados desde
 * el catálogo y el detail. Queda la edición de categorías para otro alcance.
 */
@Component({
  standalone: true,
  imports: [SgfidmProductosOrganismComponent],
  selector: 'sgfidm-productos',
  template: `
    <sgfidm-productos-organism
      [productos]="productos"
      [totalGeneral]="128"
      [totalActivos]="114"
      [totalBajoStock]="3"
      (action)="onaction($event)"
      (agregarProducto)="agregarProducto()"
      (categorias)="abrirCategorias()"
    />
    @if (info()) {
      <p class="productos-page__info" role="status">{{ info() }}</p>
    }
  `,
  styles: `
    .productos-page__info {
      margin: 12px 0 0;
      font-size: 11px;
      color: var(--sgfidm-color-warning, #9a6b14);
      font-family: var(--sgfidm-font-family);
    }
  `,
})
export class ProductosComponent {
  private readonly router = inject(Router);

  readonly info = signal('');

  readonly productos: ProductoCatalogDto[] = [
    { id: 'P-018', code: 'PROD-018', codeBarras: productoMock('PROD-018').codeBarras, name: productoMock('PROD-018').name, categoria: productoMock('PROD-018').categoria, precioVenta: '$185.00', costo: '$92.00', existencias: productoMock('PROD-018').existencias, status: 'activo' },
    { id: 'P-019', code: 'PROD-019', codeBarras: productoMock('PROD-019').codeBarras, name: productoMock('PROD-019').name, categoria: productoMock('PROD-019').categoria, precioVenta: '$220.00', costo: '$118.00', existencias: productoMock('PROD-019').existencias, bajoStock: true, status: 'activo' },
    { id: 'P-022', code: 'PROD-022', codeBarras: productoMock('PROD-022').codeBarras, name: productoMock('PROD-022').name, categoria: productoMock('PROD-022').categoria, precioVenta: '$249.00', costo: '$140.00', existencias: productoMock('PROD-022').existencias, bajoStock: true, status: 'activo' },
    { id: 'P-031', code: 'PROD-031', name: productoMock('PROD-031').name, categoria: productoMock('PROD-031').categoria, precioVenta: '$48.00', existencias: productoMock('PROD-031').existencias, bajoStock: true, status: 'activo' },
    { id: 'P-020', code: 'PROD-020', name: 'Café soluble', categoria: 'Café y té', precioVenta: '$150.00', costo: '$98.00', existencias: 18, status: 'activo' },
    { id: 'P-032', code: 'PROD-032', name: 'Pan de cash', categoria: 'Panadería', precioVenta: '$38.00', costo: '$25.00', existencias: 24, status: 'activo' },
  ];

  agregarProducto(): void {
    this.router.navigate(['/products/registrar']);
  }

  abrirCategorias(): void {
    this.info.set('');
    this.router.navigate(['/products/categories']);
  }

  onaction(producto: ProductoCatalogDto): void {
    this.router.navigate(['/products', producto.code]);
  }
}


