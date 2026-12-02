import { Component, inject, signal } from '@angular/core';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { Router } from '@angular/router';
import {
  SgfidmProductosOrganismComponent,
  ProductoCatalogDto,
} from '../../../../shared/components/organisms/products-list/sgfidm-products-organism.component';

/**
 * PROD-01 — Productos: Catálogo (Módulo 04), modo Solo.
 * Compone el organismo canónico del DS con datos mock del catálogo global.
 *
 * PROD-03/04/05/06 (detalle, edición, categorías y archivado) enlazados desde
 * el catálogo y el detalle. Queda la edición de categorías para otro alcance.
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
      (accion)="onAccion($event)"
      (agregarProducto)="agregarProducto()"
      (categorias)="abrirCategorias()"
    />
    @if (aviso()) {
      <p class="productos-page__aviso" role="status">{{ aviso() }}</p>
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

  readonly aviso = signal('');

  readonly productos: ProductoCatalogDto[] = [
    { id: 'P-018', codigo: 'PROD-018', codigoBarras: productoMock('PROD-018').codigoBarras, nombre: productoMock('PROD-018').nombre, categoria: productoMock('PROD-018').categoria, precioVenta: '$185.00', costo: '$92.00', existencias: productoMock('PROD-018').existencias, status: 'activo' },
    { id: 'P-019', codigo: 'PROD-019', codigoBarras: productoMock('PROD-019').codigoBarras, nombre: productoMock('PROD-019').nombre, categoria: productoMock('PROD-019').categoria, precioVenta: '$220.00', costo: '$118.00', existencias: productoMock('PROD-019').existencias, bajoStock: true, status: 'activo' },
    { id: 'P-022', codigo: 'PROD-022', codigoBarras: productoMock('PROD-022').codigoBarras, nombre: productoMock('PROD-022').nombre, categoria: productoMock('PROD-022').categoria, precioVenta: '$249.00', costo: '$140.00', existencias: productoMock('PROD-022').existencias, bajoStock: true, status: 'activo' },
    { id: 'P-031', codigo: 'PROD-031', nombre: productoMock('PROD-031').nombre, categoria: productoMock('PROD-031').categoria, precioVenta: '$48.00', existencias: productoMock('PROD-031').existencias, bajoStock: true, status: 'activo' },
    { id: 'P-020', codigo: 'PROD-020', nombre: 'Café soluble', categoria: 'Café y té', precioVenta: '$150.00', costo: '$98.00', existencias: 18, status: 'activo' },
    { id: 'P-032', codigo: 'PROD-032', nombre: 'Pan de caja', categoria: 'Panadería', precioVenta: '$38.00', costo: '$25.00', existencias: 24, status: 'activo' },
  ];

  agregarProducto(): void {
    this.router.navigate(['/products/registrar']);
  }

  abrirCategorias(): void {
    this.aviso.set('');
    this.router.navigate(['/products/categories']);
  }

  onAccion(producto: ProductoCatalogDto): void {
    this.router.navigate(['/products', producto.codigo]);
  }
}


