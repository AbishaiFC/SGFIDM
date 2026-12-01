import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';

/**
 * SgfidmDialog — Dialog molecule of the SGFIDM Design System.
 *
 * COMPONENT_SET 195:2761 with 2 variants: confirm and destructive.
 * Anatomy (Figma): icon-circle, title, body, actions (Cancel + Confirm/Delete).
 * Design decision: "Dialog: always with clear secondary action and initial focus
 * on Cancel in destructives." (No elevation/dialog — flat fills/strokes.)
 *
 * Usage:
 *   <sgfidm-dialog variant="confirm"
 *     title="¿Confirmar acción?"
 *     message="Esta operación se registrará en el historial…"
 *     confirmLabel="Confirmar"
 *     (confirm)="onConfirm()" (cancel)="onCancel()" />
 */
@Component({
  selector: 'sgfidm-dialog',
  standalone: true,
  imports: [SgfidmIconComponent, CommonModule, SgfidmButtonComponent],
  templateUrl: './sgfidm-dialog.component.html',
  styleUrl: './sgfidm-dialog.component.scss',
})
export class SgfidmDialogComponent {
  // ── Inputs ─────────────────────────────────────────────────────────────────
  variant = input<'confirm' | 'destructive'>('confirm');
  title = input.required<string>();
  message = input('');
  confirmLabel = input<string | null>(null);
  cancelLabel = input<string | null>(null);
  showCancel = input(true);

  // ── Outputs ────────────────────────────────────────────────────────────────
  confirm = output<void>();
  cancel = output<void>();
}
