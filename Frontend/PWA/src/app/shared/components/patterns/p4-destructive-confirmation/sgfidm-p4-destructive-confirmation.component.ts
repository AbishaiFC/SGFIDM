import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmDialogComponent } from '../../molecules/dialog/sgfidm-dialog.component';

/**
 * SgfidmP4confirmationDestructiva — Patrón P4 Confirmación destructiva del Design System SGFIDM.
 *
 * P4 "Confirmación destructiva": Fondo ink-900 @40 % · primaria destructiva · una · Cancelar enfocado.
 *
 * Componente wrapper sobre SgfidmDialog (variant="destructive").
 *
 * Uso:
 *   <sgfidm-p4-confirmation-destructiva
 *     [title]="'¿Eliminar producto?'"
 *     [message]="'Se eliminará permanentemente'"
 *     [confirmLabel]="'Eliminar'"
 *     (confirm)="onConfirm()" />
 */
@Component({
  selector: 'sgfidm-p4-confirmation-destructiva',
  standalone: true,
  imports: [CommonModule, SgfidmDialogComponent],
  templateUrl: './sgfidm-p4-destructive-confirmation.component.html',
  styleUrl: './sgfidm-p4-destructive-confirmation.component.scss',
})
export class SgfidmP4confirmationDestructivaComponent {
  /** Título de la confirmación. */
  title = input.required<string>();

  /** Mensaje explicativo. */
  message = input('');

  /** Etiqueta del botón confirmativo (default del dialog: "Eliminar"). */
  confirmLabel = input<string>('');

  /** Emite cuando el User confirma la acción destructiva. */
  confirm = output<void>();

  onConfirm(): void {
    this.confirm.emit();
  }
}

