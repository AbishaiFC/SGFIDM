import { SgfidmSelectComponent } from '../../molecules/select/sgfidm-select.component';
import { Component, computed, input, output, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmEmptyStateComponent } from '../../molecules/empty-state/sgfidm-empty-state.component';
import { SgfidmSearchBarComponent } from '../../molecules/search-bar/sgfidm-search-bar.component';
import { SgfidmPaginationComponent } from '../../molecules/pagination/sgfidm-pagination.component';
import { SgfidmChipComponent } from '../../atoms/chip/sgfidm-chip.component';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';
import {
  SgfidmTableComponent,
  TableColumn,
  TableRow,
} from '../../molecules/table/sgfidm-table.component';

export type InventoryStatus = 'Con stock' | 'Bajo stock' | 'Agotado' | 'Sin alerta';
export type InventoryFilter = 'Todos' | 'Con stock' | 'Bajo stock' | 'Agotados' | 'Sin alerta';

/** DTO de una fila de existencias generales (INV-01). */
export interface InventoryProductDto {
  id: string;
  code: string;
  barcode?: string;
  name: string;
  category: string;
  cost: string;
  price: string;
  stock: number;
  criticalStock: number;
  status: InventoryStatus;
}

/**
 * SgfidmInventarioOrganism — Existencias generales (INV-01, Módulo 05),
 * canon Figma 1145:82832 en modo Solo.
 *
 * Compone PanelCard, SearchBar, Chip, Button y Pagination del DS. El modo Solo
 * no tiene selector de sucursal (existencias del negocio).
 *
 * Ajustes, alertas y movimientos (INV-02/03/04/05/06/07/08) implementados.
 * Quedan las existencias por sucursal (INV-09..12) para cuando exista backend.
 */
@Component({
  selector: 'sgfidm-inventario-organism',
  standalone: true,
  imports: [SgfidmSelectComponent,
    CommonModule,
    FormsModule,
    SgfidmPanelCardComponent,
    SgfidmEmptyStateComponent,
    SgfidmSearchBarComponent,
    SgfidmPaginationComponent,
    SgfidmChipComponent,
    SgfidmButtonComponent,
    SgfidmTableComponent,
  ],
  templateUrl: './sgfidm-inventario-organism.component.html',
  styleUrl: './sgfidm-inventario-organism.component.scss',
})
export class SgfidmInventarioOrganismComponent {
  products = input<InventoryProductDto[]>([]);
  total = input<number>(0);
  totalLowStock = input<number>(0);
  totalOutOfStock = input<number>(0);

  readonly action = output<InventoryProductDto>();
  readonly registerMovement = output<void>();
  readonly adjust = output<void>();
  readonly alerts = output<void>();

  readonly filters: InventoryFilter[] = [
    'Todos',
    'Con stock',
    'Bajo stock',
    'Agotados',
    'Sin alerta',
  ];
  readonly itemsPerPage = 6;

  readonly categories = ['Todas las categorías', 'Café y té', 'Panadería', 'Accesorios'];
  readonly category = signal('Todas las categorías');

  readonly search = signal('');
  readonly statusFilter = signal<InventoryFilter>('Todos');
  readonly page = signal(1);

  readonly criticalStock = computed(() =>
    this.products().filter((p) => p.status === 'Bajo stock' || p.status === 'Agotado'),
  );
  readonly showEmptyState = computed(() => this.products().length === 0);

  readonly filtered = computed(() => {
    const q = this.search().trim().toLowerCase();
    const filter = this.statusFilter();
    return this.products().filter((p) => {
      const match =
        !q ||
        p.name.toLowerCase().includes(q) ||
        p.code.toLowerCase().includes(q) ||
        (p.barcode ?? '').includes(q);
      const matchesStatus =
        filter === 'Todos' ||
        (filter === 'Agotados' ? p.status === 'Agotado' : p.status === filter);
      return match && matchesStatus;
    });
  });

  readonly totalPages = computed(() =>
    Math.max(1, Math.ceil(this.filtered().length / this.itemsPerPage)),
  );
  readonly paginated = computed(() => {
    const start = (this.page() - 1) * this.itemsPerPage;
    return this.filtered().slice(start, start + this.itemsPerPage);
  });
  readonly range = computed(() => {
    const start = (this.page() - 1) * this.itemsPerPage + 1;
    const end = Math.min(this.page() * this.itemsPerPage, this.filtered().length);
    return `${start}–${end}`;
  });

  readonly tableColumns: TableColumn[] = [
    {
      key: 'name',
      header: 'Producto',
      value: (fila) => String(fila['name']),
      secondary: (fila) => `${fila['code']} · ${fila['barcode'] || '—'}`,
    },
    { key: 'category', header: 'Categoría' },
    { key: 'stock', header: 'Existencias' },
    { key: 'criticalStock', header: 'Mínimo' },
    { key: 'status', header: 'Estado' },
    { key: 'price', header: 'Precio' },
  ];

  get tableRows(): TableRow[] {
    return this.paginated() as unknown as TableRow[];
  }

  onRow(fila: TableRow): void {
    this.action.emit(fila as unknown as InventoryProductDto);
  }

  get totalProducts(): string {
    return String(this.total() || this.products().length);
  }
  get totalCriticalStock(): string {
    return String(this.totalLowStock() || this.criticalStock().length);
  }

  selectFilter(filter: InventoryFilter): void {
    this.statusFilter.set(filter);
    this.page.set(1);
  }

  changePage(page: number): void {
    this.page.set(page);
  }

  onAction(prod: InventoryProductDto): void {
    this.action.emit(prod);
  }
}
