import { Component, input, model, output } from '@angular/core';

/**
 * SgfidmChip — Átomo de chip/etiqueta.
 *
 * Variantes (según Design System SGFIDM §04.1.6):
 *   Variant: filter | category | status
 *   State: default | selected | disabled
 *   Objetivo táctil: mínimo 44×44px
 *
 * Tokens: --sgfidm-color-primary, --sgfidm-color-surface, --sgfidm-color-outline,
 *         --sgfidm-color-text-primary, --sgfidm-color-on-primary, --sgfidm-color-text-secondary
 */
@Component({
  standalone: true,
  selector: 'sgfidm-chip',
  imports: [],
  templateUrl: './sgfidm-chip.component.html',
  styleUrl: './sgfidm-chip.component.scss',
})
export class SgfidmChipComponent {
  readonly variant = input<'filter' | 'category' | 'status'>('filter');
  readonly selected = model<boolean>(false);
  readonly disabled = input(false);
  readonly click = output<void>();

  onClick(event: Event): void {
    // Evita el doble disparo: output `click` + burbujeo del clic nativo al host.
    event?.stopPropagation();
    if (this.disabled()) {
      event?.preventDefault();
      return;
    }
    this.selected.set(!this.selected());
    this.click.emit();
  }
}
