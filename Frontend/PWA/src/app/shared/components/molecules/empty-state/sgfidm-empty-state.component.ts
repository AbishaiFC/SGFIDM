import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';

@Component({
  selector: 'sgfidm-empty-state',
  standalone: true,
  imports: [SgfidmIconComponent, CommonModule, SgfidmButtonComponent],
  templateUrl: './sgfidm-empty-state.component.html',
  styleUrl: './sgfidm-empty-state.component.scss',
})
export class SgfidmEmptyStateComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  icon = input<string>('folder_off');
  title = input.required<string>();
  message = input<string>('');
  actionLabel = input<string>('');
  actionIcon = input<string>('');

  // ── Outputs ────────────────────────────────────────────────────────────────
  action = output<void>();
}
