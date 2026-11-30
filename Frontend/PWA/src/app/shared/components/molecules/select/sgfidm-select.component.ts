import { Component, ElementRef, HostListener, inject, input, model, output, signal } from '@angular/core';
import { SgfidmIconComponent } from '../../atoms/icon/sgfidm-icon.component';
import { SgfidmDropdownItemComponent } from '../dropdown-item/sgfidm-dropdown-item.component';

let siguienteId = 0;

/**
 * SgfidmSelect — Select Field del DS (§04.1.14) sin control nativo del
 * navegador: botón disparador + lista desplegable con `sgfidm-dropdown-item`.
 *
 * El disparador replica el campo de Text Field (44 px, radio 6 px, stroke 1 px,
 * etiqueta arriba de 11 px). La lista usa los tokens de superficie/outline y
 * el item canónico del DS. Soporta teclado WAI-ARIA (flechas, Home/End,
 * Enter/Espacio, Escape) y cierre al hacer clic fuera.
 */
@Component({
  selector: 'sgfidm-select',
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmDropdownItemComponent],
  templateUrl: './sgfidm-select.component.html',
  styleUrl: './sgfidm-select.component.scss',
})
export class SgfidmSelectComponent {
  private readonly host = inject<ElementRef<HTMLElement>>(ElementRef);
  private readonly id = ++siguienteId;

  readonly options = input<string[]>([]);
  readonly value = model<string>('');
  readonly label = input('');
  readonly ariaLabel = input('');
  readonly placeholder = input('Selecciona…');
  readonly disabled = input(false);
  readonly selectionChange = output<string>();

  readonly abierto = signal(false);
  readonly listId = `sgfidm-select-list-${this.id}`;
  readonly labelId = `sgfidm-select-label-${this.id}`;

  toggle(): void {
    if (this.disabled()) {
      return;
    }
    if (this.abierto()) {
      this.cerrar();
    } else {
      this.abrir();
    }
  }

  elegir(opcion: string): void {
    if (this.disabled() || !this.options().includes(opcion)) {
      return;
    }
    this.value.set(opcion);
    this.selectionChange.emit(opcion);
    this.cerrar();
  }

  onTriggerKeydown(event: KeyboardEvent): void {
    if (this.disabled()) {
      return;
    }
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp' || event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      this.abrir(event.key === 'ArrowUp' ? this.options().length - 1 : this.indiceActual());
    } else if (event.key === 'Escape') {
      this.cerrar();
    }
  }

  onOptionKeydown(event: KeyboardEvent, index: number): void {
    const total = this.options().length;
    let destino: number | null = null;

    switch (event.key) {
      case 'ArrowDown': destino = (index + 1) % total; break;
      case 'ArrowUp': destino = (index - 1 + total) % total; break;
      case 'Home': destino = 0; break;
      case 'End': destino = total - 1; break;
      case 'Enter':
      case ' ':
        event.preventDefault();
        this.elegir(this.options()[index]);
        this.enfoqueDisparador();
        return;
      case 'Escape':
        event.preventDefault();
        this.cerrar();
        this.enfoqueDisparador();
        return;
      case 'Tab':
        this.cerrar();
        return;
      default:
        return;
    }

    event.preventDefault();
    this.enfoqueOpcion(destino);
  }

  @HostListener('document:click', ['$event'])
  onDocumentClick(event: Event): void {
    if (this.abierto() && !this.host.nativeElement.contains(event.target as Node)) {
      this.cerrar();
    }
  }

  private indiceActual(): number {
    const i = this.options().indexOf(this.value());
    return i === -1 ? 0 : i;
  }

  private abrir(indice = this.indiceActual()): void {
    this.abierto.set(true);
    queueMicrotask(() => this.enfoqueOpcion(indice));
  }

  private cerrar(): void {
    this.abierto.set(false);
  }

  private opciones(): HTMLElement[] {
    return [...this.host.nativeElement.querySelectorAll<HTMLElement>('[role="option"]')];
  }

  private enfoqueOpcion(indice: number): void {
    this.opciones()[indice]?.focus();
  }

  private enfoqueDisparador(): void {
    this.host.nativeElement.querySelector<HTMLButtonElement>('[role="combobox"]')?.focus();
  }
}
