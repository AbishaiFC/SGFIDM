import { CommonModule } from '@angular/common';
import { Component, TemplateRef, input, output, signal } from '@angular/core';

/** Generic row of the DS table. */
export interface TableRow {
  [key: string]: unknown;
}

/** Context exposed to cell templates. */
export interface TableCellContext {
  $implicit: TableRow;
  row: TableRow;
  column: TableColumn;
}

/** Definition of a column of `sgfidm-table`. */
export interface TableColumn {
  key: string;
  header: string;
  align?: 'left' | 'center' | 'right';
  width?: string;
  sortable?: boolean;
  /** Main value; if not given, `row[key]` is used. */
  value?: (row: TableRow) => string;
  /** Second line shown only in `comfortable` density. */
  secondary?: (row: TableRow) => string;
  /** Custom template for rich cells (badges, icons, actions…). */
  cellTemplate?: TemplateRef<TableCellContext>;
}

/**
 * SgfidmTable — Canonical table of the SGFIDM DS (`SGFIDM/Table`).
 *
 * Two densities: `compact` (44 px, simple rows) and `comfortable`
 * (64 px, cell with title and secondary). The table is semantic, supports
 * visible sorting, empty state, cell templates and internal horizontal
 * scroll for mobile.
 */
@Component({
  selector: 'sgfidm-table',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './sgfidm-table.component.html',
  styleUrl: './sgfidm-table.component.scss',
})
export class SgfidmTableComponent {
  readonly columns = input<TableColumn[]>([]);
  readonly rows = input<TableRow[]>([]);
  readonly density = input<'compact' | 'comfortable'>('compact');
  readonly sortedColumn = input<string>('');
  readonly emptyMessage = input('Sin resultados');
  readonly ariaLabel = input('Tabla de datos');
  readonly trackByKey = input<string>('id');
  readonly interactive = input(false);
  readonly rowClass = input('');
  readonly showActions = input(false);
  readonly rowActions = input<TemplateRef<{ $implicit: TableRow; row: TableRow }> | null>(null);

  readonly rowClick = output<TableRow>();
  readonly sortChange = output<string>();

  /** Internal backup ordering when the consumer does not control `sortedColumn`. */
  readonly sortedInternal = signal('');

  activeSortColumn(): string {
    return this.sortedColumn() || this.sortedInternal();
  }

  valueFor(column: TableColumn, row: TableRow): string {
    if (column.value) {
      return column.value(row);
    }
    const value = row[column.key];
    return value === null || value === undefined ? '' : String(value);
  }

  secondaryFor(column: TableColumn, row: TableRow): string {
    return column.secondary ? column.secondary(row) : '';
  }

  ariaSortFor(column: TableColumn): string | null {
    if (!column.sortable || this.activeSortColumn() !== column.key) {
      return null;
    }
    return 'ascending';
  }

  trackRow = (_: number, row: TableRow): unknown => row[this.trackByKey()] ?? _;

  onSort(column: TableColumn): void {
    if (!column.sortable) {
      return;
    }
    this.sortedInternal.set(column.key);
    this.sortChange.emit(column.key);
  }

  onRowClick(row: TableRow): void {
    if (this.interactive()) {
      this.rowClick.emit(row);
    }
  }

  onRowKeydown(event: KeyboardEvent, row: TableRow): void {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      this.rowClick.emit(row);
    }
  }
}
