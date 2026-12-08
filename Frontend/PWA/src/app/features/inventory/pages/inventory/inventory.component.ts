import { Component, inject } from '@angular/core';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { Router } from '@angular/router';
import {
  SgfidmInventarioOrganismComponent,
  ProductoInventarioDto,
} from '../../../../shared/components/organisms/inventory/sgfidm-inventory-organism.component';

/**
 * INV-01 — Inventario: Existencias generales (Módulo 05), mode Solo.
 * Compone el organismo canónico del DS con data mock del catálogo.
 *
 * INV-02 detail, INV-03/05/06/07 movimientos, INV-04 historial e INV-08
 * alerts implementados. ToDo: existencias por branch cuando el business
 * opere con branches.
 */
@Component({
  standalone: true,
  imports: [SgfidmInventarioOrganismComponent],
  selector: 'sgfidm-inventario',
  template: `
    <sgfidm-inventario-organism
      [productos]="productos"
      [totalGeneral]="totalGeneral"
      [totalBajoStock]="totalBajoStock"
      [totalAgotados]="totalAgotados"
      (action)="onaction($event)"
      (alerts)="verAlertas()"
      (ajustar)="registrar('ajuste')"
      (registrarMovimiento)="registrar('entrada')"
    />
  `,
})
export class InventarioComponent {
  private readonly router = inject(Router);

  readonly totalGeneral = 58;
  readonly totalBajoStock = 6;
  readonly totalAgotados = 2;

  readonly productos: ProductoInventarioDto[] = [
    { id: 'P-018', code: 'PROD-018', codeBarras: productoMock('PROD-018').codeBarras, name: productoMock('PROD-018').name, categoria: productoMock('PROD-018').categoria, costo: '$120.00', precio: '$185.00', stock: productoMock('PROD-018').existencias, stockCritico: productoMock('PROD-018').minimo, status: productoMock('PROD-018').status },
    { id: 'P-019', code: 'PROD-019', codeBarras: productoMock('PROD-019').codeBarras, name: productoMock('PROD-019').name, categoria: productoMock('PROD-019').categoria, costo: '$150.00', precio: '$220.00', stock: productoMock('PROD-019').existencias, stockCritico: productoMock('PROD-019').minimo, status: productoMock('PROD-019').status },
    { id: 'P-022', code: 'PROD-022', codeBarras: productoMock('PROD-022').codeBarras, name: productoMock('PROD-022').name, categoria: productoMock('PROD-022').categoria, costo: '$170.00', precio: '$249.00', stock: productoMock('PROD-022').existencias, stockCritico: productoMock('PROD-022').minimo, status: productoMock('PROD-022').status },
    { id: 'P-031', code: 'PROD-031', name: productoMock('PROD-031').name, categoria: productoMock('PROD-031').categoria, costo: '$32.00', precio: '$48.00', stock: productoMock('PROD-031').existencias, stockCritico: productoMock('PROD-031').minimo, status: productoMock('PROD-031').status },
    { id: 'P-020', code: 'PROD-020', codeBarras: '7501031310014', name: 'Café soluble', categoria: 'Café y té', costo: '$98.00', precio: '$150.00', stock: 18, stockCritico: 6, status: 'Con stock' },
    { id: 'P-032', code: 'PROD-032', codeBarras: '7501031310045', name: 'Pan de cash', categoria: 'Panadería', costo: '$25.00', precio: '$38.00', stock: 24, stockCritico: 6, status: 'Con stock' },
    { id: 'P-033', code: 'PROD-033', name: 'Azúcar 1kg', categoria: 'Panadería', costo: '$18.00', precio: '$29.00', stock: 4, stockCritico: 5, status: 'Bajo stock' },
    { id: 'P-034', code: 'PROD-034', name: 'Servilleta', categoria: 'Accesorios', costo: '$12.00', precio: '$22.00', stock: 0, stockCritico: 3, status: 'Agotado' },
  ];

  onaction(producto: ProductoInventarioDto): void {
    this.router.navigate(['/inventory', producto.code]);
  }

  verAlertas(): void {
    this.router.navigate(['/inventory/alerts']);
  }

  registrar(type: string): void {
    this.router.navigate(['/inventory/movimientos/registrar'], { queryParams: { type } });
  }
}


