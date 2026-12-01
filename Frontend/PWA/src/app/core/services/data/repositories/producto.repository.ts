import { Observable } from 'rxjs';
import { Product } from '../../../../models/producto.model';

export abstract class ProductRepository {
  abstract list(): Observable<Product[]>;
  abstract get(code: string): Observable<Product | undefined>;
  abstract create(product: Omit<Product, 'code'>): Observable<Product>;
  abstract update(code: string, changes: Partial<Product>): Observable<Product>;
  abstract archive(code: string): Observable<void>;
  abstract reactivate(code: string): Observable<void>;
}
