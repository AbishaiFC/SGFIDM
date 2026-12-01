import { SgfidmSelectComponent } from '../../molecules/select/sgfidm-select.component';
import { Component, computed, input, output, signal } from '@angular/core';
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

export interface ProductCatalogDto {
  id: string;
  code: string;
  barcode?: string;
  name: string;
  category: string;
  salePrice: string;
  cost?: string;
  stock: number;
  lowStock?: boolean;
  status: 'activo' | 'archivado';
}

export type ProductFilter = 'Activos' | 'Todos' | 'Archivados' | 'Solo bajo stock';

/**
 * SgfidmProductosOrganism — Catálogo de productos (PROD-01, Módulo 04) en modo Solo.
 * Canon Figma 1045:138457 adaptado: sin sucursal ni precios por sucursal.
 * Compone PanelCard, SearchBar, Chip, Button y Pagination del DS.
 *
 * Las filas enlazan a PROD-03 y el encabezado a PROD-02/PROD-05; PROD-04 y
 * PROD-06 se resuelven en la vista de detalle. Menú de acciones por definir.
 */
@Component({
  selector: 'sgfidm-productos-organism',
  standalone: true,
  imports: [SgfidmSelectComponent,
    FormsModule,
    SgfidmPanelCardComponent,
    SgfidmEmptyStateComponent,
    SgfidmSearchBarComponent,
    SgfidmPaginationComponent,
    SgfidmChipComponent,
    SgfidmButtonComponent,
    SgfidmTableComponent,
  ],
  templateUrl: './sgfidm-productos-organism.component.html',
  styleUrl: './sgfidm-productos-organism.component.scss',
})
export class SgfidmProductosOrganismComponent {
  products = input<ProductCatalogDto[]>([]);
  total = input<number>(0);
  totalActive = input<number>(0);
  totalLowStock = input<number>(0);

  readonly action = output<ProductCatalogDto>();
  readonly addProduct = output<void>();
  readonly categories = output<void>();

  readonly filters: ProductFilter[] = ['Activos', 'Todos', 'Archivados', 'Solo bajo stock'];
  readonly itemsPerPage = 4;

  readonly search = signal('');
  readonly category = signal('Todas las categorías');
  readonly filter = signal<ProductFilter>('Activos');
  readonly page = signal(1);

  readonly availableCategories = computed(() => [
    'Todas las categorías',
    ...new Set(this.products().map((p) => p.category)),
  ]);

  readonly filtered = computed(() => {
    const q = this.search().trim().toLowerCase();
    const cat = this.category();
    const filter = this.filter();
    return this.products().filter((p) => {
      const matchesText =
        !q ||
        p.name.toLowerCase().includes(q) ||
        p.code.toLowerCase().includes(q) ||
        (p.barcode ?? '').includes(q);
      const matchesCategory = cat === 'Todas las categorías' || p.category === cat;
      const matchesFilter =
        filter === 'Todos' ||
        (filter === 'Activos' && p.status === 'activo') ||
        (filter === 'Archivados' && p.status === 'archivado') ||
        (filter === 'Solo bajo stock' && !!p.lowStock);
      return matchesText && matchesCategory && matchesFilter;
    });
  });

  readonly totalPages = computed(() => Math.max(1, Math.ceil(this.filtered().length / this.itemsPerPage)));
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
    { key: 'salePrice', header: 'Precio base' },
    { key: 'cost', header: 'Costo', value: (fila) => String(fila['cost'] || '—') },
    { key: 'stock', header: 'Existencias' },
    {
      key: 'status',
      header: 'Estado',
      value: (fila) =>
        fila['lowStock']
          ? 'Bajo stock'
          : fila['status'] === 'activo'
            ? 'Activo'
            : 'Archivado',
    },
  ];

  get tableRows(): TableRow[] {
    return this.paginated() as unknown as TableRow[];
  }

  onRow(fila: TableRow): void {
    this.action.emit(fila as unknown as ProductCatalogDto);
  }

  get totalProducts(): string {
    return String(this.total() || this.products().length);
  }
  get totalActiveText(): string {
    return String(this.totalActive() || this.products().filter((p) => p.status === 'activo').length);
  }

  select(filter: ProductFilter): void {
    this.filter.set(filter);
    this.page.set(1);
  }

  changePage(page: number): void {
    this.page.set(page);
  }

  onAction(prod: ProductCatalogDto): void {
    this.action.emit(prod);
  }
}
