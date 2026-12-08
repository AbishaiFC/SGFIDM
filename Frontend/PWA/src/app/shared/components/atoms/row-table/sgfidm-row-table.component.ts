import { Component, input } from '@angular/core';


@Component({
  standalone: true,
  selector: 'sgfidm-row-table',
  imports: [],
  templateUrl: './sgfidm-row-table.component.html',
  styleUrl: './sgfidm-row-table.component.scss',
})
export class SgfidmRowTableComponent {
  readonly variant = input<'odd' | 'even'>('odd');
  readonly selected = input<boolean>(false);
  readonly disabled = input<boolean>(false);
}