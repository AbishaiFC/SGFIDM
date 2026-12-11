// Ticket FL-F2-17 — Widget SfIndicatorCard.
// Refs: PWA molecules/indicator-card; eyebrow/value/delta; rejilla 1-2 columnas según ancho.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Widget de tarjeta de indicador reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra eyebrow, valor principal y delta secundario.
class SfIndicatorCard extends StatelessWidget {
  const SfIndicatorCard({
    super.key,
    required this.eyebrow,
    required this.value,
    this.delta = '',
  });

  /// Etiqueta pequeña (caps) del indicador.
  final String eyebrow;

  /// Dato principal.
  final String value;

  /// Delta secundario opcional.
  final String delta;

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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              eyebrow.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8.0),
            // El valor monetario nunca rompe la tarjeta: se escala a una
            // sola línea en vez de envolver y desbordar la celda (FL-F7-02).
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (delta.isNotEmpty) ...[
              const SizedBox(height: 4.0),
              Text(
                delta,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
