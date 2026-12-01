import { Component, input, output, forwardRef } from '@angular/core';
import { ControlValueAccessor, NG_VALUE_ACCESSOR } from '@angular/forms';
import { SgfidmTextFieldComponent } from '../../atoms/text-field/sgfidm-text-field.component';
import { SGFIDM_ICONS } from '../../atoms/icon/sgfidm-icon.component';

/**
 * SgfidmSearchBar — Molécula de barra de búsqueda del Design System SGFIDM.
 *
 * Campo de búsqueda simple (320×44 px) que compone `sgfidm-text-field`,
 * consumiendo su estilo outlined del DS (borde outline, radio-md, superficie
 * y foco con ring) en lugar de redefinir estilos propios. Añade icono de
 * búsqueda y acción de borrar.
 *
 * Uso:
 *   <sgfidm-search-bar [(ngModel)]="query" (search)="onSearch()" />
 */
@Component({
  selector: 'sgfidm-search-bar',
  standalone: true,
  imports: [SgfidmTextFieldComponent],
  templateUrl: './sgfidm-search-bar.component.html',
  styleUrl: './sgfidm-search-bar.component.scss',
  providers: [
    { provide: NG_VALUE_ACCESSOR, useExisting: forwardRef(() => SgfidmSearchBarComponent), multi: true },
  ],
})
export class SgfidmSearchBarComponent implements ControlValueAccessor {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  placeholder = input<string>('Buscar productos, ventas, empleados…');
  disabled = input(false);

  // ── Outputs ────────────────────────────────────────────────────────────────
  search = output<void>();

  /** Iconos del canon DS, no literales en la plantilla. */
  readonly searchIcon = SGFIDM_ICONS.search;
  readonly clearIcon = SGFIDM_ICONS.close;

  // ── Value (ControlValueAccessor) ──────────────────────────────────────────
  private _value = '';
  private _onChange: ((v: string) => void) | null = null;
  private _onTouched: (() => void) | null = null;

  get value(): string {
    return this._value;
  }

  set value(v: string) {
    this._value = v;
  }

  writeValue(obj: string | null): void {
    this._value = obj ?? '';
  }

  registerOnChange(fn: (v: string) => void): void {
    this._onChange = fn;
  }

  registerOnTouched(fn: () => void): void {
    this._onTouched = fn;
  }

  setDisabledState(isDisabled: boolean): void {
    // Mutable via input, store as private for CVA compliance
    this._disabled = isDisabled;
  }

  private _disabled = false;

  onChange(value: string): void {
    this._value = value;
    this._onChange?.(this._value);
  }

  onBlur(): void {
    this._onTouched?.();
  }

  onClear(): void {
    this._value = '';
    this._onChange?.('');
    this.search.emit();
  }

  onSearchKeyDown(event: KeyboardEvent): void {
    if (event.key === 'Enter') {
      this.search.emit();
    }
  }

  hasValue(): boolean {
    return !!this._value;
  }
}
