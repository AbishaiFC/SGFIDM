import { HttpClient } from '@angular/common/http';
import { Observable, map } from 'rxjs';
import { environment } from '../../../../environments/environment';
import type { ApiResource } from '../api/api-routes';

/**
 * Repositorio HTTP genérico. Todas las vistas pasan por esta única puerta:
 * cambiar `environment.apiBaseUrl` cambia el origen de los datos.
 */
export class CrudApiRepository<T extends object> {
  constructor(protected readonly http: HttpClient, protected readonly resource: ApiResource) {}

  protected get url(): string {
    return `${environment.apiBaseUrl}/${this.resource}`;
  }

  list(): Observable<T[]> {
    return this.http.get<T[]>(this.url);
  }

  get(code: string): Observable<T | undefined> {
    return this.http.get<T>(`${this.url}/${code}`);
  }

  create(dto: Partial<T>): Observable<T> {
    return this.http.post<T>(this.url, dto);
  }

  update(code: string, changes: Partial<T>): Observable<T> {
    return this.http.patch<T>(`${this.url}/${code}`, changes);
  }

  remove(code: string): Observable<void> {
    return this.http.delete<void>(`${this.url}/${code}`);
  }

  /** Filtro en cliente mientras el backend no exponga query params. */
  where(predicate: (item: T) => boolean): Observable<T[]> {
    return this.list().pipe(map((items) => items.filter(predicate)));
  }
}
