/**
 * Base de datos en memoria de la API mock, hidratada desde IndexedDB.
 * Todas las escrituras pasan por aquí y se guardan en la cache offline.
 * Es el único lugar donde se mutan los datos mock.
 */

import { Injectable } from '@angular/core';
import { IndexedDbService } from '../persistence/indexed-db.service';
import { isApiResource, type ApiResource } from './api-routes';
import { MOCK_SEED } from './mock-api.seed';

function clone<T>(value: T): T {
  return JSON.parse(JSON.stringify(value)) as T;
}

@Injectable({ providedIn: 'root' })
export class MockApiStore {
  private readonly collections = new Map<ApiResource, unknown[]>();
  /** El interceptor espera a esta promesa antes de responder. */
  readonly ready: Promise<void>;

  constructor(private readonly cache: IndexedDbService) {
    this.ready = this.hydrate();
  }

  private async hydrate(): Promise<void> {
    const keys = await this.cache.keys();
    for (const resource of Object.keys(MOCK_SEED) as ApiResource[]) {
      const key = `collection:${resource}`;
      const stored = keys.includes(key) ? await this.cache.get<unknown[]>(key) : undefined;
      const initial = stored ?? clone(MOCK_SEED[resource]);
      this.collections.set(resource, initial);
      if (!stored) await this.cache.set(key, initial);
    }
    // Colecciones creadas en runtime (no presentes en la semilla).
    for (const key of keys.filter((k) => k.startsWith('collection:'))) {
      const resource = key.slice('collection:'.length);
      if (isApiResource(resource) && !this.collections.has(resource)) {
        this.collections.set(resource, (await this.cache.get<unknown[]>(key)) ?? []);
      }
    }
  }

  list(resource: ApiResource): unknown[] {
    return clone(this.collections.get(resource) ?? []);
  }

  get(resource: ApiResource, code: string): unknown | undefined {
    const found = (this.collections.get(resource) ?? []).find((item) => this.codeOf(item) === code);
    return found === undefined ? undefined : clone(found);
  }

  create(resource: ApiResource, item: Record<string, unknown>): unknown {
    const items = this.collections.get(resource) ?? [];
    items.push(clone(item));
    this.collections.set(resource, items);
    void this.persist(resource);
    return clone(item);
  }

  update(resource: ApiResource, code: string, changes: Record<string, unknown>): unknown | undefined {
    const items = this.collections.get(resource) ?? [];
    const index = items.findIndex((item) => this.codeOf(item) === code);
    if (index < 0) return undefined;
    const updated = { ...(items[index] as Record<string, unknown>), ...changes, updatedAt: new Date().toISOString() };
    items[index] = updated;
    this.collections.set(resource, items);
    void this.persist(resource);
    return clone(updated);
  }

  remove(resource: ApiResource, code: string): boolean {
    const items = this.collections.get(resource) ?? [];
    const next = items.filter((item) => this.codeOf(item) !== code);
    if (next.length === items.length) return false;
    this.collections.set(resource, next);
    void this.persist(resource);
    return true;
  }

  /** Restablece la semilla (útil para onboarding/demo y tests). */
  async reset(): Promise<void> {
    await this.cache.clear();
    this.collections.clear();
    await this.hydrate();
  }

  private async persist(resource: ApiResource): Promise<void> {
    await this.cache.set(`collection:${resource}`, clone(this.collections.get(resource) ?? []));
  }

  private codeOf(item: unknown): string | undefined {
    if (typeof item !== 'object' || item === null) return undefined;
    const record = item as Record<string, unknown>;
    const code = record['code'] ?? record['id'];
    return typeof code === 'string' ? code : undefined;
  }
}
