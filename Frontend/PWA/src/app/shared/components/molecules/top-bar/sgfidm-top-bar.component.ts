import { Component, input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmSearchBarComponent } from '../search-bar/sgfidm-search-bar.component';

/**
 * SgfidmTopBar — Top bar molecule of the SGFIDM Design System.
 *
 * Top navigation bar (1112×64 px, surface #FFFFFF fill, no shadow).
 * Anatomy (Figma `SGFIDM/Top bar` 195:2863): breadcrumbs "SGFIDM / Module / View"
 * (#575757 text-secondary / #8B8B8B text-muted) + "Search…" field.
 *
 * Usage:
 *   <sgfidm-top-bar breadcrumbs="['SGFIDM', 'POS', 'Terminal']" [showSearch]="false" />
 */
@Component({
  selector: 'sgfidm-top-bar',
  standalone: true,
  imports: [CommonModule, SgfidmSearchBarComponent],
  templateUrl: './sgfidm-top-bar.component.html',
  styleUrl: './sgfidm-top-bar.component.scss',
})
export class SgfidmTopBarComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  /** Navigation breadcrumbs, separated by "/". Default: ['SGFIDM']. */
  breadcrumbs = input<string[]>(['SGFIDM']);
  /** Search enabled (default true). */
  showSearch = input(true);
  /** Search field text (default "Search…"). */
  searchPlaceholder = input('Buscar…');
}
