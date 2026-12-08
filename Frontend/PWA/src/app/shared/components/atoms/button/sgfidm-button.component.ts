import { Component, computed, input, output } from '@angular/core';


@Component({
  standalone: true,
  selector: 'sgfidm-button',
  imports: [],
  templateUrl: './sgfidm-button.component.html',
  styleUrl: './sgfidm-button.component.scss',
})
export class SgfidmButtonComponent {
  readonly type = input<'primary' | 'secondary' | 'tertiary' | 'destructive'>('primary');
  readonly size = input<'sm' | 'md' | 'lg'>('md');
  readonly disabled = input(false);
  readonly loading = input(false);
  readonly click = output<void>();

  readonly fullWidth = input(false);
  readonly width = input<string>('');
  readonly height = input<string>('');

  readonly buttonWidth = computed(() => (this.fullWidth() ? '100%' : this.width() || null));

  readonly buttonHeight = computed(() => {
    if (this.height()) {
      return this.height();
    }
    const map = {
      sm: 'var(--sgfidm-btn-height-sm)',
      md: 'var(--sgfidm-btn-height-md)',
      lg: 'var(--sgfidm-btn-height-lg)',
    };
    return map[this.size()];
  });

  readonly paddingX = computed(() => {
    const map = { sm: '13px', md: '18px', lg: '22px' };
    return map[this.size()];
  });

  onClick(event: Event): void {
    event?.stopPropagation();
    if (this.disabled() || this.loading()) {
      event?.preventDefault();
      return;
    }
    this.click.emit();
  }
}
