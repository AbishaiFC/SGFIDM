import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable, map } from 'rxjs';
import { environment } from '../../../../environments/environment';
import { Producto } from '../../../models/producto.model';
import { ProductoRepository } from '../../services/data/repositories/producto.repository';
import type { CategoryCode, Product } from '../models';

function toProducto(product: Product): Producto {
  return {
    code: product.code,
    name: product.name,
    codeBarras: product.barcode,
    categoria: product.categoryCode,
    description: product.description,
    precioVenta: product.salePrice,
    costoAdquisicion: product.acquisitionCost,
    stockMinimo: product.minimumStock,
    stockActual: product.stock,
    unidadMedida: product.unitOfMeasure,
    activo: product.activo,
    fechaCreacion: new Date(product.createdAt),
    fechaActualizacion: product.updatedAt ? new Date(product.updatedAt) : undefined,
  };
}

/**
 * Implementación HTTP de ProductoRepository. Mantiene el contrato legacy
 * (modelo `Producto`) mientras el resto del sistema migra al nuevo `Product`.
 */
@Injectable({ providedIn: 'root' })
export class ProductoApiRepository implements ProductoRepository {
  private readonly http = inject(HttpClient);
  private readonly url = `${environment.apiBaseUrl}/products`;

  listar(): Observable<Producto[]> {
    return this.http.get<Product[]>(this.url).pipe(map((items) => items.map(toProducto)));
  }

  obtener(code: string): Observable<Producto | undefined> {
    return this.http.get<Product>(`${this.url}/${code}`).pipe(map((item) => toProducto(item)));
  }

  crear(producto: Omit<Producto, 'code'>): Observable<Producto> {
    const body: Partial<Product> = {
      name: producto.name,
      barcode: producto.codeBarras,
      categoryCode: producto.categoria as CategoryCode | undefined,
      description: producto.description,
      salePrice: producto.precioVenta,
      acquisitionCost: producto.costoAdquisicion,
      minimumStock: producto.stockMinimo,
      stock: producto.stockActual,
      unitOfMeasure: producto.unidadMedida,
      activo: producto.activo,
      stockState: 'Con stock',
      createdAt: new Date().toISOString(),
    };
    return this.http.post<Product>(this.url, body).pipe(map(toProducto));
  }

  actualizar(code: string, cambios: Partial<Producto>): Observable<Producto> {
    const body: Partial<Product> = {
      name: cambios.name,
      barcode: cambios.codeBarras,
      categoryCode: cambios.categoria as CategoryCode | undefined,
      description: cambios.description,
      salePrice: cambios.precioVenta,
      acquisitionCost: cambios.costoAdquisicion,
      minimumStock: cambios.stockMinimo,
      stock: cambios.stockActual,
      unitOfMeasure: cambios.unidadMedida,
    };
    return this.http.patch<Product>(`${this.url}/${code}`, body).pipe(map(toProducto));
  }

  archive(code: string): Observable<void> {
    return this.http.patch<Product>(`${this.url}/${code}`, { activo: false }).pipe(map(() => undefined));
  }

  reactive(code: string): Observable<void> {
    return this.http.patch<Product>(`${this.url}/${code}`, { activo: true }).pipe(map(() => undefined));
  }
}
