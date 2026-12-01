import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import {
  InventoryProductDto,
  SgfidmInventarioOrganismComponent,
} from '../../../../shared/components/organisms/inventario/sgfidm-inventario-organism.component';

/**
 * INV-01 — Existencias generales en modo Solo.
 * Compone el organismo del sistema de diseño con datos mock del catálogo.
 */
@Component({
  standalone: true,
  imports: [SgfidmInventarioOrganismComponent],
  selector: 'sgfidm-inventario',
  template: `
    <sgfidm-inventario-organism
      [products]="products"
      [total]="totalProducts"
      [totalLowStock]="totalLowStock"
      [totalOutOfStock]="totalOutOfStock"
      (action)="openProduct($event)"
      (alerts)="viewAlerts()"
      (adjust)="register('ajuste')"
      (registerMovement)="register('entrada')"
    />
  `,
})
export class InventarioComponent {
  private readonly router = inject(Router);

  readonly totalProducts = 58;
  readonly totalLowStock = 6;
  readonly totalOutOfStock = 2;

  readonly products: InventoryProductDto[] = [
    { id: 'P-018', code: 'PROD-018', barcode: productoMock('PROD-018').codigoBarras, name: productoMock('PROD-018').nombre, category: productoMock('PROD-018').categoria, cost: '$120.00', price: '$185.00', stock: productoMock('PROD-018').existencias, criticalStock: productoMock('PROD-018').minimo, status: productoMock('PROD-018').estado },
    { id: 'P-019', code: 'PROD-019', barcode: productoMock('PROD-019').codigoBarras, name: productoMock('PROD-019').nombre, category: productoMock('PROD-019').categoria, cost: '$150.00', price: '$220.00', stock: productoMock('PROD-019').existencias, criticalStock: productoMock('PROD-019').minimo, status: productoMock('PROD-019').estado },
    { id: 'P-022', code: 'PROD-022', barcode: productoMock('PROD-022').codigoBarras, name: productoMock('PROD-022').nombre, category: productoMock('PROD-022').categoria, cost: '$170.00', price: '$249.00', stock: productoMock('PROD-022').existencias, criticalStock: productoMock('PROD-022').minimo, status: productoMock('PROD-022').estado },
    { id: 'P-031', code: 'PROD-031', name: productoMock('PROD-031').nombre, category: productoMock('PROD-031').categoria, cost: '$32.00', price: '$48.00', stock: productoMock('PROD-031').existencias, criticalStock: productoMock('PROD-031').minimo, status: productoMock('PROD-031').estado },
    { id: 'P-020', code: 'PROD-020', barcode: '7501031310014', name: 'Café soluble', category: 'Café y té', cost: '$98.00', price: '$150.00', stock: 18, criticalStock: 6, status: 'Con stock' },
    { id: 'P-032', code: 'PROD-032', barcode: '7501031310045', name: 'Pan de caja', category: 'Panadería', cost: '$25.00', price: '$38.00', stock: 24, criticalStock: 6, status: 'Con stock' },
    { id: 'P-033', code: 'PROD-033', name: 'Azúcar 1kg', category: 'Panadería', cost: '$18.00', price: '$29.00', stock: 4, criticalStock: 5, status: 'Bajo stock' },
    { id: 'P-034', code: 'PROD-034', name: 'Servilleta', category: 'Accesorios', cost: '$12.00', price: '$22.00', stock: 0, criticalStock: 3, status: 'Agotado' },
  ];

  openProduct(product: InventoryProductDto): void {
    this.router.navigate(['/inventario', product.code]);
  }

  viewAlerts(): void {
    this.router.navigate(['/inventario/alertas']);
  }

  register(type: string): void {
    this.router.navigate(['/inventario/movimientos/registrar'], { queryParams: { tipo: type } });
  }
}
