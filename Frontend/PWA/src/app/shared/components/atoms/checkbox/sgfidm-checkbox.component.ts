import { Component, input, model, output } from '@angular/core';

/**
 * SgfidmCheckbox — Átomo de casilla de verificación.
 *
 * Variantes (según Design System SGFIDM §04.1.3):
 *   State: default | selected | disabled
 *   Objetivo táctil: mínimo 44×44px
 *   cash interior: 18×18px, radio 4px, fill+stroke #2A2A2A (primary)
 *
 * Tokens: --sgfidm-color-primary, --sgfidm-color-on-primary, --sgfidm-color-surface,
 *         --sgfidm-color-outline, --sgfidm-color-text-disabled, --sgfidm-radius-sm
 */
@Component({
  standalone: true,
  selector: 'sgfidm-checkbox',
  imports: [],
  templateUrl: './sgfidm-checkbox.component.html',
  styleUrl: './sgfidm-checkbox.component.scss',
})
export class SgfidmCheckboxComponent {
  readonly label = input('');
  readonly checked = model<boolean>(false);
  readonly disabled = input(false);
  readonly change = output<boolean>();

  onChange(event: Event): void {
    if (this.disabled()) {
      event.preventDefault();
      return;
    }
    const target = event.target as HTMLInputElement;
    const newValue = target.checked;
    this.checked.set(newValue);
    this.change.emit(newValue);
  }
}
