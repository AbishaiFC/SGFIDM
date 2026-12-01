import { Component, computed, input, model, output } from '@angular/core';
import { SgfidmIconComponent } from '../../atoms/icon/sgfidm-icon.component';

/**
 * SgfidmSegmentedButton — selección única entre 2 y 5 opciones.
 *
 * Patrón Material Design 3 "Segmented button":
 *   contenedor totalmente redondeado, segmentos de ancho igual, divisores
 *   1 px y check solo en el segmento seleccionado.
 *
 * Traducción al Design System SGFIDM:
 *   outline 1 px + surface (§04.1.6), seleccionado primary/on-primary
 *   (convención DS para estados selected), radio full, foco 1.5 px y
 *   objetivo táctil de 44 px. No es un chip: un chip es una etiqueta
 *   independiente; aquí las opciones forman un único control.
 */
@Component({
  standalone: true,
  selector: 'sgfidm-segmented-button',
  imports: [SgfidmIconComponent],
  templateUrl: './sgfidm-segmented-button.component.html',
  styleUrl: './sgfidm-segmented-button.component.scss',
})
export class SgfidmSegmentedButtonComponent {
  readonly options = input<string[]>([]);
  readonly value = model<string>('');
  readonly ariaLabel = input('Opciones');
  readonly disabled = input(false);
  readonly selectionChange = output<string>();

  readonly selectedIndex = computed(() => this.options().indexOf(this.value()));

  isSelected(option: string): boolean {
    return this.value() === option;
  }

  select(option: string): void {
    if (this.disabled() || this.isSelected(option)) {
      return;
    }
    this.value.set(option);
    this.selectionChange.emit(option);
  }

  /** Roving tabindex y navegación WAI-ARIA para el radiogroup. */
  onKeydown(event: KeyboardEvent, index: number): void {
    const total = this.options().length;
    if (!total || this.disabled()) {
      return;
    }

    let next: number;
    switch (event.key) {
      case 'ArrowRight':
      case 'ArrowDown':
        next = (index + 1) % total;
        break;
      case 'ArrowLeft':
      case 'ArrowUp':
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
    this.select(this.options()[next]);

    const buttons = (event.currentTarget as HTMLElement)
      .parentElement?.querySelectorAll<HTMLButtonElement>('[role="radio"]');
    buttons?.[next]?.focus();
  }
}
