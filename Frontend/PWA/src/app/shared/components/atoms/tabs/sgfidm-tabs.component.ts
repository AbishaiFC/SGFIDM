import { Component, input, model, output } from '@angular/core';

/**
 * SgfidmTabs — Átomo de pestañas.
 *
 * Según Design System SGFIDM §04.1.7:
 *   90×44 px · indicador 58×2 px fill text-primary · etiqueta 15 px
 *   inactive: text-muted (#8B8B8B) · active: text-primary (#1C1C1C)
 *
 * Aquí sí aplica el foco: es una unidad usable e interactiva, no un adorno.
 * Sigue el patrón roving tabindex (solo la activa entra en el orden de
 * tabulación) y las flechas / Home / End mueven la selección.
 */
@Component({
  standalone: true,
  selector: 'sgfidm-tabs',
  imports: [],
  templateUrl: './sgfidm-tabs.component.html',
  styleUrl: './sgfidm-tabs.component.scss',
})
export class SgfidmTabsComponent {
  readonly activeTab = model<string>('');
  readonly tabs = input<string[]>([]);
  readonly tabClick = output<string>();
  readonly ariaLabel = input('Pestañas');

  readonly isActive = (tabId: string) => this.activeTab() === tabId;

  selectTab(tabId: string): void {
    this.activeTab.set(tabId);
    this.tabClick.emit(tabId);
  }

  /** Navegación de teclado WAI-ARIA para el patrón tablist. */
  onKeydown(event: KeyboardEvent, index: number): void {
    const total = this.tabs().length;
    if (!total) {
      return;
    }

    let next: number;
    switch (event.key) {
      case 'ArrowRight':
        next = (index + 1) % total;
        break;
      case 'ArrowLeft':
        next = (index - 1 + total) % total;
        break;
      case 'Home':
        next = 0;
        break;
      case 'End':
        next = total - 1;
        break;
      default:
        return;
    }

    event.preventDefault();
    this.selectTab(this.tabs()[next]);

    const buttons = (event.currentTarget as HTMLElement)
      .parentElement?.querySelectorAll<HTMLButtonElement>('[role="tab"]');
    buttons?.[next]?.focus();
  }
}
