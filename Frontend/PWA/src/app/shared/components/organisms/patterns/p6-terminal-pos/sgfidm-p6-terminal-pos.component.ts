import { Component, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmSearchBarComponent } from '../../../molecules/search-bar/sgfidm-search-bar.component';
import { SgfidmButtonComponent } from '../../../atoms/button/sgfidm-button.component';
import { FormsModule } from '@angular/forms';

/** DTO of cart row (P6). */
export interface P6CartRow {
  id: string;
  name: string;
  quantity: number;
  unitPrice: string;
}

/**
 * SgfidmP6TerminalPos — P6 Terminal POS pattern of the SGFIDM Design System.
 *
 * P6 "Terminal POS": Unified search + cart + payment; open drawer required; =48 px/action.
 *
 * Usage:
 *   <sgfidm-p6-terminal-pos [rows]="cart" (pay)="onPay()" (addRow)="onAdd()" />
 */
@Component({
  selector: 'sgfidm-p6-terminal-pos',
  standalone: true,
  imports: [CommonModule, FormsModule, SgfidmSearchBarComponent, SgfidmButtonComponent],
  templateUrl: './sgfidm-p6-terminal-pos.component.html',
  styleUrl: './sgfidm-p6-terminal-pos.component.scss',
})
export class SgfidmP6TerminalPosComponent {
  /** Cart rows. */
  rows: P6CartRow[] = [];

  /** Unified search filter. */
  query = '';

  /** Cart total. */
  get total(): string {
    const toNumber = (value: string): number => parseFloat(value.replace(/[^0-9.-]/g, '')) || 0;
    return this.rows.reduce((sum, r) => sum + toNumber(r.unitPrice) * r.quantity, 0).toFixed(2);
  }

  /** Emits when paying the cart. */
  pay = output();

  /** Emits when adding a row to the cart. */
  addRow = output();
}
