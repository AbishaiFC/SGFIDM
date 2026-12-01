import { inject } from '@angular/core';
import { Observable, of } from 'rxjs';
import { delay } from 'rxjs/operators';
import { ProductRepository } from '../repositories/producto.repository';
import { Product } from '../../../../models/producto.model';

/**
 * Mock implementation of ProductRepository.
 * Uses of() + delay() to simulate network latency.
 * Easy to replace with ProductApiRepository when backend is ready.
 */
export class ProductMockRepository implements ProductRepository {
  private products: Product[] = [
    {
      code: 'PROD-001',
      name: 'Harina de Trigo 1kg',
      barcode: '7501051400012',
      category: 'ABARROTES',
      salePrice: 28.5,
      acquisitionCost: 18.0,
      minStock: 10,
      currentStock: 45,
      unitOfMeasure: 'pza',
      active: true,
      createdAt: new Date('2026-01-15'),
    },
    {
      code: 'PROD-002',
      name: 'Aceite Vegetal 900ml',
      barcode: '7501051400029',
      category: 'ABARROTES',
      salePrice: 45.0,
      acquisitionCost: 32.0,
      minStock: 5,
      currentStock: 12,
      unitOfMeasure: 'pza',
      active: true,
      createdAt: new Date('2026-01-15'),
    },
  ];

  list(): Observable<Product[]> {
    return of([...this.products]).pipe(delay(400));
  }

  get(code: string): Observable<Product | undefined> {
    return of(this.products.find((p) => p.code === code)).pipe(delay(300));
  }

  create(product: Omit<Product, 'code'>): Observable<Product> {
    const newProduct: Product = {
      ...product,
      code: `PROD-${String(this.products.length + 1).padStart(3, '0')}`,
      createdAt: new Date(),
    };
    this.products.push(newProduct);
    return of(newProduct).pipe(delay(500));
  }

  update(code: string, changes: Partial<Product>): Observable<Product> {
    const idx = this.products.findIndex((p) => p.code === code);
    if (idx === -1) {
      throw new Error(`Product ${code} not found`);
    }
    this.products[idx] = { ...this.products[idx], ...changes };
    return of(this.products[idx]).pipe(delay(400));
  }

  archive(code: string): Observable<void> {
    const idx = this.products.findIndex((p) => p.code === code);
    if (idx === -1) {
      throw new Error(`Product ${code} not found`);
    }
    this.products[idx].active = false;
    return of(undefined).pipe(delay(300));
  }

  reactivate(code: string): Observable<void> {
    const idx = this.products.findIndex((p) => p.code === code);
    if (idx === -1) {
      throw new Error(`Product ${code} not found`);
    }
    this.products[idx].active = true;
    return of(undefined).pipe(delay(300));
  }
}
