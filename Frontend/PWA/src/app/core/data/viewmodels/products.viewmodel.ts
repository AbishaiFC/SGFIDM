/** PROD-01 — Catálogo como ViewModel (filtros antes dispersos en la vista). */

import { Injectable, computed, inject, signal } from '@angular/core';
import type { Product, StockState } from '../models';
import { PRODUCTS_REPOSITORY } from '../providers';
import type { CrudApiRepository } from '../repositories/crud-api.repository';
import { CollectionViewModel } from './base.viewmodel';
import { SessionViewModel } from './session.viewmodel';

@Injectable({ providedIn: 'root' })
export class ProductsViewModel extends CollectionViewModel<Product> {
  private readonly session = inject(SessionViewModel);
  readonly category = signal<string | null>(null);
  readonly stockState = signal<StockState | null>(null);
  readonly search = signal('');

  constructor() {
    super(inject(PRODUCTS_REPOSITORY) as CrudApiRepository<Product>);
  }

  readonly filtered = computed(() => {
    const category = this.category();
    const stockState = this.stockState();
    const search = this.search().trim().toLowerCase();
    return this.items().filter((p) => {
      if (!p.activo) return false;
      if (category && p.categoryCode !== category) return false;
      if (stockState && p.stockState !== stockState) return false;
      if (search && !(`${p.name} ${p.code}`.toLowerCase().includes(search))) return false;
      return true;
    });
  });

  /** G10: el Usuario común no ve costos ni márgenes. */
  readonly showCosts = computed(() => this.session.showCosts());

  readonly total = computed(() => this.items().reduce((sum, p) => sum + p.stock, 0));
  readonly lowStock = computed(() => this.items().filter((p) => p.stockState === 'Bajo stock').length);
  readonly outOfStock = computed(() => this.items().filter((p) => p.stockState === 'Agotado').length);
}
