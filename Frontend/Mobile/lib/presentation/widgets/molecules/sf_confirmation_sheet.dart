// Ticket FL-F2-31 — Widget SfConfirmationSheet.
// Refs: PWA FIN-08/POS-02 como drawer; en Android ruta de pantalla completa (nota Figma 190:16602).

import 'package:flutter/material.dart';

/// Widget de hoja de confirmación reutilizable con API declarativa y Material 3 móvil.
///
/// En Android se implementa como ruta de pantalla completa.
class SfConfirmationSheet extends StatelessWidget {
  const SfConfirmationSheet({
    super.key,
    required this.title,
    this.message = '',
    this.confirmLabel = 'Confirmar',
    this.cancelLabel = 'Cancelar',
    this.isDestructive = false,
    this.onConfirm,
    this.onCancel,
    this.child,
  });

  /// Título de la hoja.
  final String title;

  /// Mensaje de la hoja.
  final String message;

  /// Etiqueta del botón de confirmación.
  final String confirmLabel;

  /// Etiqueta del botón de cancelación.
  final String cancelLabel;

  /// Si la acción es destructiva.
  final bool isDestructive;

  /// Callback de confirmación.
  final VoidCallback? onConfirm;

  /// Callback de cancelación.
  final VoidCallback? onCancel;

  /// Contenido adicional.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: onCancel,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (message.isNotEmpty)
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              if (child != null) ...[
                const SizedBox(height: 16.0),
                Expanded(child: child!),
              ],
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: FilledButton(
                      onPressed: onConfirm,
                      style: isDestructive
                          ? FilledButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                            )
                          : null,
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
