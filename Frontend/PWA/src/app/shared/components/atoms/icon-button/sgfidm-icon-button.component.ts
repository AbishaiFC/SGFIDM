import { Component, input, output } from '@angular/core';

/**
 * SgfidmIconButton — Átomo de botón de ícono.
 *
 * Según Design System SGFIDM §04.1.2:
 *   40×40 px · radio full (999 px) · icono 20 px
 *   standard/default: transparente · standard/disabled: background (#EDEDED)
 *   filled/default: primary (#2A2A2A) · filled/disabled: outline-variant (#DBDBDB)
 *
 * El foco lo aporta la clase global `.sgfidm-focus-ring` (1.5 px, token),
 * igual que Button y Chip: no se duplica aquí. El `ariaLabel` se enlaza al
 * `<button>` interior y también alimenta el `title` (guideline DS:
 * "Icon Button siempre con tooltip").
 */
@Component({
  standalone: true,
  selector: 'sgfidm-icon-button',
  imports: [],
  templateUrl: './sgfidm-icon-button.component.html',
  styleUrl: './sgfidm-icon-button.component.scss',
})
export class SgfidmIconButtonComponent {
  readonly type = input<'standard' | 'filled'>('standard');
  readonly disabled = input(false);
  readonly ariaLabel = input('');
  readonly click = output<void>();

  onClick(event: Event): void {
    // Evita el doble disparo: output `click` + burbujeo del clic nativo al host.
    event?.stopPropagation();
    if (this.disabled()) {
      event?.preventDefault();
      return;
    }
    this.click.emit();
  }
}
