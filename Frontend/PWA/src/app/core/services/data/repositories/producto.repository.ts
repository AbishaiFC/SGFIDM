import { Observable } from 'rxjs';
import { Producto } from '../../../../models/producto.model';

/**
 * Contrato del repositorio de Productos.
 * Implementaciones: ProductoMockRepository (mock) / ProductoApiRepository (API real).
 * Las vistas dependen solo de esta interfaz; cambiar la implementación es cuestión de provider.
 */
export abstract class ProductoRepository {
  abstract listar(): Observable<Producto[]>;
  abstract obtener(code: string): Observable<Producto | undefined>;
  abstract crear(producto: Omit<Producto, 'code'>): Observable<Producto>;
  abstract actualizar(code: string, cambios: Partial<Producto>): Observable<Producto>;
  abstract archive(code: string): Observable<void>;
  abstract reactive(code: string): Observable<void>;
}
