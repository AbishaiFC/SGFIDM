import { Component, computed, input, output } from '@angular/core';
import { SgfidmIconComponent } from '../icon/sgfidm-icon.component';

@Component({
  standalone: true,
  selector: 'sgfidm-header-table',
  imports: [SgfidmIconComponent],
  templateUrl: './sgfidm-header-table.component.html',
  styleUrl: './sgfidm-header-table.component.scss',
})
export class SgfidmHeaderTableComponent {
  readonly title = input.required<string>();
  readonly icon = input<boolean>(false);
  readonly initialSort = input<'none' | 'asc' | 'desc'>('none');
  readonly sortChange = output<'asc' | 'desc'>();
  
  readonly sortState = computed<'none' | 'asc' | 'desc'>(() => {
    const initial = this.initialSort();
    return initial === 'none' ? 'asc' : initial;
  });

  readonly toggleIcon = computed<string>(() => {
    return this.sortState() === 'asc' ? 'arrow_up' : 'arrow_down';
  });

  onToggleClick(): void {
    const next: 'asc' | 'desc' = this.sortState() === 'asc' ? 'desc' : 'asc';
    this.sortChange.emit(next);
  }
}