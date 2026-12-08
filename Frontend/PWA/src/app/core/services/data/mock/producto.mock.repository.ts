import { inject } from '@angular/core';
import { Observable, of } from 'rxjs';
import { delay } from 'rxjs/operators';
import { ProductoRepository } from '../repositories/producto.repository';
import { Producto } from '../../../../models/producto.model';

/**
 * Implementación mock de ProductoRepository.
 * Usa of() + delay() para simular latencia de red.
 * Fácil de reemplazar por ProductoApiRepository cuando el backend esté listo.
 */
export class ProductoMockRepository implements ProductoRepository {
  private productos: Producto[] = [
    {
      code: 'PROD-001',
      name: 'Harina de Trigo 1kg',
      codeBarras: '7501051400012',
      categoria: 'ABARROTES',
      precioVenta: 28.5,
      costoAdquisicion: 18.0,
      stockMinimo: 10,
      stockActual: 45,
      unidadMedida: 'pza',
      activo: true,
      fechaCreacion: new Date('2026-01-15'),
    },
    {
      code: 'PROD-002',
      name: 'Aceite Vegetal 900ml',
      codeBarras: '7501051400029',
      categoria: 'ABARROTES',
      precioVenta: 45.0,
      costoAdquisicion: 32.0,
      stockMinimo: 5,
      stockActual: 12,
      unidadMedida: 'pza',
      activo: true,
      fechaCreacion: new Date('2026-01-15'),
    },
  ];

  listar(): Observable<Producto[]> {
    return of([...this.productos]).pipe(delay(400));
  }

  obtener(code: string): Observable<Producto | undefined> {
    return of(this.productos.find((p) => p.code === code)).pipe(delay(300));
  }

  crear(producto: Omit<Producto, 'code'>): Observable<Producto> {
    const nuevo: Producto = {
      ...producto,
      code: `PROD-${String(this.productos.length + 1).padStart(3, '0')}`,
      fechaCreacion: new Date(),
    };
    this.productos.push(nuevo);
    return of(nuevo).pipe(delay(500));
  }

  actualizar(code: string, cambios: Partial<Producto>): Observable<Producto> {
    const idx = this.productos.findIndex((p) => p.code === code);
    if (idx === -1) {
      throw new Error(`Producto ${code} no encontrado`);
    }
    this.productos[idx] = { ...this.productos[idx], ...cambios };
    return of(this.productos[idx]).pipe(delay(400));
  }

  archive(code: string): Observable<void> {
    const idx = this.productos.findIndex((p) => p.code === code);
    if (idx === -1) {
      throw new Error(`Producto ${code} no encontrado`);
    }
    this.productos[idx].activo = false;
    return of(undefined).pipe(delay(300));
  }

  reactive(code: string): Observable<void> {
    const idx = this.productos.findIndex((p) => p.code === code);
    if (idx === -1) {
      throw new Error(`Producto ${code} no encontrado`);
    }
    this.productos[idx].activo = true;
    return of(undefined).pipe(delay(300));
  }
}
