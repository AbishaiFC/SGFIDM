import { Component, Input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SharedModule } from '../../../../shared.module';
import { SgfidmPaginationComponent } from '../../../molecules/pagination/sgfidm-pagination.component';
import { TableColumn, TableRow } from '../../../molecules/table/sgfidm-table.component';

/** DTO for an administrative table row (P3). */
export interface P3Row {
  id: string;
  [key: string]: string | number | boolean;
}

/** DTO for a row action (actions at the end). */
export interface P3RowAction {
  id: string;
}

/**
 * SgfidmP3TablaAdministrativa — P3 Administrative Table pattern of the SGFIDM Design System.
 *
 * P3 "Administrative Table": CAPS header · 44 px row · actions at the end ·
 * visible sorting · pagination `‹ n ›`. Rendering is delegated to `sgfidm-table`.
 *
 * Usage:
 *   <sgfidm-p3-tabla-administrativa [columns]="['nombre','precio']" [rows]="rows"
 *     (action)="onAction($event)" />
 */
@Component({
  selector: 'sgfidm-p3-tabla-administrativa',
  standalone: true,
  imports: [CommonModule, SharedModule, SgfidmPaginationComponent],
  templateUrl: './sgfidm-p3-tabla-administrativa.component.html',
  styleUrl: './sgfidm-p3-tabla-administrativa.component.scss',
})
export class SgfidmP3TablaAdministrativaComponent {
  /** Column headers (header is shown in CAPS). */
  @Input() columns: string[] = [];

  /** Data rows. */
  @Input() rows: P3Row[] = [];

  /** Columns adapted to the canonical sgfidm-table component. */
  get columnasTabla(): TableColumn[] {
    return this.columns.map((column) => ({ key: column, header: column, sortable: true }));
  }

  /** Number of rows per page. */
  @Input() pageSize = 10;

  /** Current page (0-based). */
  @Input() page = 0;

  /** Emits a row action. */
  action = output<P3RowAction>();

  /** Rows filtered by page. */
  get pageRows(): P3Row[] {
    const start = this.page * this.pageSize;
    return this.rows.slice(start, start + this.pageSize);
  }

  /** Total number of pages. */
  get totalPages(): number {
    return Math.max(1, Math.ceil((this.rows.length || 0) / this.pageSize));
  }

  /** Emits the action associated with a row (actions at the end). */
  onAction(row: TableRow): void {
    this.action.emit({ id: String(row['id'] ?? '') });
  }

  /** Emits the active column change for visible sorting (sort). */
  sortChange = output<string>();

  /** Marks the sorted column and emits the change. */
  onSort(column: string): void {
    this.sortedColumn = column;
    this.sortChange.emit(column);
  }

  /** Currently sorted column (visible sort). */
  sortedColumn = '';
}
