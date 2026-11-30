import { CommonModule } from '@angular/common';
import { Component, TemplateRef, input, output, signal } from '@angular/core';

/** Fila genérica de la tabla del DS. */
export interface TableRow {
  [key: string]: unknown;
}

/** Contexto expuesto a las plantillas de celda. */
export interface TableCellContext {
  $implicit: TableRow;
  row: TableRow;
  column: TableColumn;
}

/** Definición de una columna de `sgfidm-table`. */
export interface TableColumn {
  key: string;
  header: string;
  align?: 'left' | 'center' | 'right';
  width?: string;
  sortable?: boolean;
  /** Valor principal; si no se da, se usa `row[key]`. */
  value?: (row: TableRow) => string;
  /** Segunda línea que solo se muestra en densidad `comfortable`. */
  secondary?: (row: TableRow) => string;
  /** Plantilla personalizada para celdas ricas (badges, iconos, acciones…). */
  cellTemplate?: TemplateRef<TableCellContext>;
}

/**
 * SgfidmTable — Tabla canónica del DS SGFIDM (`SGFIDM/Table`).
 *
 * Dos densidades: `compact` (44 px, filas simples) y `comfortable`
 * (64 px, celda con título y secondary). La tabla es semántica, soporta
 * orden visible, estado vacío, plantillas de celda y scroll horizontal
 * interno para móvil.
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

  /** Orden interno de respaldo cuando el consumidor no controla `sortedColumn`. */
  readonly sortedInterno = signal('');

  columnaOrdenada(): string {
    return this.sortedColumn() || this.sortedInterno();
  }

  valueFor(column: TableColumn, row: TableRow): string {
    if (column.value) {
      return column.value(row);
    }
    const valor = row[column.key];
    return valor === null || valor === undefined ? '' : String(valor);
  }

  secondaryFor(column: TableColumn, row: TableRow): string {
    return column.secondary ? column.secondary(row) : '';
  }

  ariaSortFor(column: TableColumn): string | null {
    if (!column.sortable || this.columnaOrdenada() !== column.key) {
      return null;
    }
    return 'ascending';
  }

  trackRow = (_: number, fila: TableRow): unknown => fila[this.trackByKey()] ?? _;

  onSort(column: TableColumn): void {
    if (!column.sortable) {
      return;
    }
    this.sortedInterno.set(column.key);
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
