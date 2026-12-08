import { Component, input } from '@angular/core';

/**
 * SgfidmDivider — Átomo de separador.
 *
 * Según Design System SGFIDM §04.1.8:
 *   240×1 px, fill #DBDBDB (outline-variant)
 *   Uso: "Separador: 1 px outline-variant"
 *
 * Es un átomo decorativo y no interactivo: no recibe foco, no tiene radio
 * (los elementos redondeados son los actionables) y no añade z-index.
 * Permite personalización local sin tocar los tokens globales mediante
 * `--sgfidm-divider-color`, `--sgfidm-divider-thickness` y
 * `--sgfidm-divider-length`.
 */
@Component({
  standalone: true,
  selector: 'sgfidm-divider',
  imports: [],
  templateUrl: './sgfidm-divider.component.html',
  styleUrl: './sgfidm-divider.component.scss',
  host: {
    '[class.sgfidm-divider-host--vertical]': 'vertical()',
  },
})
export class SgfidmDividerComponent {
  readonly vertical = input(false);
}
