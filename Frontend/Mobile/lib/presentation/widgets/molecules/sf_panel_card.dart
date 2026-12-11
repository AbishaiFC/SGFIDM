// Ticket FL-F2-16 — Widget SfPanelCard.
// Refs: PWA molecules/panel-card; Figma 195:2710; en Android una columna, ancho completo.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Widget de panel card reutilizable con API declarativa y Material 3 móvil.
///
/// Contenedor con encabezado opcional (eyebrow) y cuerpo liberado.
class SfPanelCard extends StatelessWidget {
  const SfPanelCard({
    super.key,
    this.eyebrow = '',
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
  });

  /// Texto de encabezado opcional (eyebrow).
  final String eyebrow;

  /// Contenido del cuerpo del panel.
  final Widget child;

  /// Padding interno del panel.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: context.shape.radiusLg,
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      color: colorScheme.surface,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (eyebrow.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  eyebrow,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            child,
          ],
        ),
      ),
    );
  }
}
