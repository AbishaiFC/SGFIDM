// Ticket FL-F2-19 — Widget SfDialog.
// Refs: PWA molecules/dialog; confirmaciones destructivas P4; AlertDialog/bottomsheet Android.

import 'package:flutter/material.dart';

/// Variantes del diálogo SfDialog.
enum SfDialogVariant {
  confirm,
  destructive,
}

/// Widget de diálogo reutilizable con API declarativa y Material 3 móvil.
///
/// Soporta variantes confirm y destructive.
class SfDialog extends StatelessWidget {
  const SfDialog({
    super.key,
    this.variant = SfDialogVariant.confirm,
    required this.title,
    this.message = '',
    this.confirmLabel,
    this.cancelLabel,
    this.showCancel = true,
    this.onConfirm,
    this.onCancel,
  });

  /// Variante del diálogo.
  final SfDialogVariant variant;

  /// Título del diálogo.
  final String title;

  /// Mensaje del diálogo.
  final String message;

  /// Etiqueta del botón de confirmación.
  final String? confirmLabel;

  /// Etiqueta del botón de cancelación.
  final String? cancelLabel;

  /// Si se muestra el botón de cancelación.
  final bool showCancel;

  /// Callback de confirmación.
  final VoidCallback? onConfirm;

  /// Callback de cancelación.
  final VoidCallback? onCancel;

  bool get _isDestructive => variant == SfDialogVariant.destructive;

  String get _defaultConfirmLabel =>
      _isDestructive ? 'Eliminar' : 'Confirmar';

  String get _defaultCancelLabel => 'Cancelar';

  IconData get _icon =>
      _isDestructive ? Icons.error_outline : Icons.help_outline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      icon: CircleAvatar(
        radius: 24.0,
        backgroundColor: colorScheme.surfaceContainerHighest,
        child: Icon(
          _icon,
          color: _isDestructive ? colorScheme.error : colorScheme.primary,
        ),
      ),
      title: Text(title),
      content: message.isNotEmpty ? Text(message) : null,
      actions: [
        if (showCancel)
          TextButton(
            onPressed: onCancel,
            child: Text(cancelLabel ?? _defaultCancelLabel),
          ),
        FilledButton(
          onPressed: onConfirm,
          style: _isDestructive
              ? FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                )
              : null,
          child: Text(confirmLabel ?? _defaultConfirmLabel),
        ),
      ],
    );
  }
}
