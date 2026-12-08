/**
 * Cache de persistencia offline basada en IndexedDB nativo (sin dependencias).
 *
 * Diseño:
 *  - Una única object store `collections` con claves compuestas
 *    `collection:<recurso>:<code>` para poder reconstruir cualquier entidad.
 *  - Feature detection: en jsdom / navegadores sin IndexedDB se usa un Map
 *    en memoria, de modo que los 591 tests siguen funcionando.
 *  - Ningún componente conoce esta clase: solo el store de la API mock.
 */

import { Injectable } from '@angular/core';
import { environment } from '../../../../environments/environment';

const STORE_NAME = 'collections';
const SEED_PREFIX = 'collection:';

@Injectable({ providedIn: 'root' })
export class IndexedDbService {
  private dbPromise: Promise<IDBDatabase | null> | null = null;
  private readonly memory = new Map<string, unknown>();
  readonly available = typeof indexedDB !== 'undefined';

  private open(): Promise<IDBDatabase | null> {
    if (!this.available) return Promise.resolve(null);
    if (!this.dbPromise) {
      this.dbPromise = new Promise<IDBDatabase | null>((resolve) => {
        const request = indexedDB.open(environment.indexedDbName, environment.indexedDbVersion);
        request.onupgradeneeded = () => {
          const db = request.result;
          if (!db.objectStoreNames.contains(STORE_NAME)) db.createObjectStore(STORE_NAME);
        };
        request.onsuccess = () => resolve(request.result);
        request.onerror = () => resolve(null);
        request.onblocked = () => resolve(null);
      });
    }
    return this.dbPromise;
  }

  private storageKey(key: string): string {
    return key.startsWith(SEED_PREFIX) ? key : `${SEED_PREFIX}${key}`;
  }

  async get<T>(key: string): Promise<T | undefined> {
    const storageKey = this.storageKey(key);
    const db = await this.open();
    if (!db) return this.memory.get(storageKey) as T | undefined;
    return new Promise<T | undefined>((resolve) => {
      const request = db.transaction(STORE_NAME, 'readonly').objectStore(STORE_NAME).get(storageKey);
      request.onsuccess = () => resolve(request.result as T | undefined);
      request.onerror = () => resolve(this.memory.get(storageKey) as T | undefined);
    });
  }

  async set<T>(key: string, value: T): Promise<void> {
    const storageKey = this.storageKey(key);
    this.memory.set(storageKey, value);
    const db = await this.open();
    if (!db) return;
    await new Promise<void>((resolve) => {
      const tx = db.transaction(STORE_NAME, 'readwrite');
      tx.objectStore(STORE_NAME).put(value, storageKey);
      tx.oncomplete = () => resolve();
      tx.onerror = () => resolve();
      tx.onabort = () => resolve();
    });
  }

  async keys(): Promise<string[]> {
    const db = await this.open();
    if (!db) return [...this.memory.keys()];
    return new Promise<string[]>((resolve) => {
      const request = db.transaction(STORE_NAME, 'readonly').objectStore(STORE_NAME).getAllKeys();
      request.onsuccess = () => {
        const fromDb = (request.result as string[]).filter((k) => k.startsWith(SEED_PREFIX));
        resolve([...new Set([...fromDb, ...this.memory.keys()])]);
      };
      request.onerror = () => resolve([...this.memory.keys()]);
    });
  }

  async clear(): Promise<void> {
    this.memory.clear();
    const db = await this.open();
    if (!db) return;
    await new Promise<void>((resolve) => {
      const tx = db.transaction(STORE_NAME, 'readwrite');
      tx.objectStore(STORE_NAME).clear();
      tx.oncomplete = () => resolve();
      tx.onerror = () => resolve();
    });
  }
}
