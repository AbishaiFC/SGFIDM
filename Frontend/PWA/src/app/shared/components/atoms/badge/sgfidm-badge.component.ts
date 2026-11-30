import { Component, input } from '@angular/core';

/**
 * SgfidmBadge — Átomo de insignia/badge.
 *
 * Variantes (según Design System SGFIDM §04.1.11):
 *   Variant: neutral | alta — error | media — warning | baja — info | exito
 *   Alto: 20px, radio 10px (radius-lg), texto blanco CAPS
 *
 * Tokens: --sgfidm-color-inverse-surface, --sgfidm-color-error, --sgfidm-color-warning,
 *         --sgfidm-color-info, --sgfidm-color-success, --sgfidm-color-on-primary,
 *         --sgfidm-radius-lg
 */
@Component({
  standalone: true,
  selector: 'sgfidm-badge',
  imports: [],
  templateUrl: './sgfidm-badge.component.html',
  styleUrl: './sgfidm-badge.component.scss',
})
export class SgfidmBadgeComponent {
  readonly variant = input<'neutral' | 'error' | 'warning' | 'info' | 'success'>('neutral');
}
