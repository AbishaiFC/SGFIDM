// Ticket FL-F2-18 — Widget SfEmptyState.
// Refs: PWA molecules/empty-state; T39 leyenda bloqueante y botón de contacto.

import 'package:flutter/material.dart';

/// Widget de estado vacío reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra ícono, título, mensaje opcional y acción opcional.
class SfEmptyState extends StatelessWidget {
  const SfEmptyState({
    super.key,
    this.icon = Icons.folder_off,
    required this.title,
    this.message = '',
    this.actionLabel = '',
    this.actionIcon,
    this.onAction,
  });

  /// Ícono a mostrar.
  final IconData icon;

  /// Título del estado vacío.
  final String title;

  /// Mensaje opcional.
  final String message;

  /// Etiqueta del botón de acción opcional.
  final String actionLabel;

  /// Ícono del botón de acción opcional.
  final IconData? actionIcon;

  /// Callback del botón de acción.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: title,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.0,
                height: 56.0,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 28.0,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16.0),
              ExcludeSemantics(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 8.0),
                ExcludeSemantics(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              if (actionLabel.isNotEmpty) ...[
                const SizedBox(height: 16.0),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: actionIcon != null
                      ? Icon(actionIcon)
                      : const SizedBox.shrink(),
                  label: Text(actionLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
