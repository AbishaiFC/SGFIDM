import { computed, signal } from '@angular/core';
import type { LoadStatus } from '../models';
import type { CrudApiRepository } from '../repositories/crud-api.repository';

/** Estado de carga compartido por todos los ViewModels (MVVM: Model → VM → View). */
export abstract class CollectionViewModel<T extends object> {
  readonly items = signal<T[]>([]);
  readonly status = signal<LoadStatus>('idle');
  readonly error = signal<string | null>(null);
  readonly loading = computed(() => this.status() === 'loading');

  protected constructor(protected readonly repository: CrudApiRepository<T>) {}

  load(): void {
    this.status.set('loading');
    this.error.set(null);
    this.repository.list().subscribe({
      next: (items) => {
        this.items.set(items);
        this.status.set('ready');
      },
      error: (err: unknown) => {
        this.error.set(err instanceof Error ? err.message : 'No se pudieron cargar los datos');
        this.status.set('error');
      },
    });
  }

  create(dto: Partial<T>): void {
    this.repository.create(dto).subscribe({
      next: (item) => this.items.update((items) => [...items, item]),
      error: (err: unknown) => this.error.set(err instanceof Error ? err.message : 'No se pudo guardar'),
    });
  }

  update(code: string, changes: Partial<T>): void {
    this.repository.update(code, changes).subscribe({
      next: (updated) => this.items.update((items) => items.map((item) => codeOf(item) === code ? updated : item)),
      error: (err: unknown) => this.error.set(err instanceof Error ? err.message : 'No se pudo actualizar'),
    });
  }

  remove(code: string): void {
    this.repository.remove(code).subscribe({
      next: () => this.items.update((items) => items.filter((item) => codeOf(item) !== code)),
      error: (err: unknown) => this.error.set(err instanceof Error ? err.message : 'No se pudo eliminar'),
    });
  }

  byCode(code: string) {
    return computed(() => this.items().find((item) => codeOf(item) === code));
  }
}

function codeOf(item: object): string | undefined {
  const record = item as Record<string, unknown>;
  const code = record['code'] ?? record['id'] ?? record['key'];
  return typeof code === 'string' ? code : undefined;
}
