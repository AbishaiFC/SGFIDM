import { Component, input } from '@angular/core';
import { CommonModule } from '@angular/common';

export type PanelSpacing = 'none' | 'compact' | 'default' | 'comfortable' | 'spacious';
export type PanelRadius = 'md' | 'lg' | 'xl';
export type PanelBodyGap = 'none' | 'xs' | 'sm' | 'md' | 'lg' | 'xl';

/**
 * SgfidmPanelCard — Molécula de panel del Design System SGFIDM.
 *
 * Fuente única de estilo del panel. Las páginas configuran variantes; nunca
 * reestilizan el componente con ::ng-deep ni selectores internos.
 * Anatomía (Figma `SGFIDM/Panel card` 195:2710): 420×150 px · radio-lg.
 */
@Component({
  selector: 'sgfidm-panel-card',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './sgfidm-panel-card.component.html',
  styleUrl: './sgfidm-panel-card.component.scss',
})
export class SgfidmPanelCardComponent {
  eyebrow = input<string>('');
  spacing = input<PanelSpacing>('default');
  radius = input<PanelRadius>('lg');
  bodyGap = input<PanelBodyGap>('sm');
  /** Ocupa toda la altura disponible del contenedor. */
  fill = input(false);
}
