// Ticket FL-F2-30 — Widget SfReportHeader.
// Refs: PWA patterns/p8-report-header; T20 encabezado contextual; filtros colapsables.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Filter del encabezado de reporte.
class SfReportFilter {
  const SfReportFilter({
    required this.key,
    required this.label,
    required this.value,
  });

  final String key;
  final String label;
  final String value;
}

/// Widget de encabezado de reporte reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra título, metadatos (periodo, branch, filters, usuario, moneda) y botón de exportar.
class SfReportHeader extends StatelessWidget {
  const SfReportHeader({
    super.key,
    required this.title,
    this.periodo = '',
    this.branch = '',
    this.filters = const [],
    this.user = '',
    this.moneda = '',
    this.onExport,
  });

  /// Título del reporte.
  final String title;

  /// Periodo del reporte.
  final String periodo;

  /// Branch del reporte.
  final String branch;

  /// Filters adicionales.
  final List<SfReportFilter> filters;

  /// Usuario generador.
  final String user;

  /// Moneda.
  final String moneda;

  /// Callback de exportación.
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.shape.md),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      color: colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 12.0,
              runSpacing: 4.0,
              children: [
                if (periodo.isNotEmpty)
                  Text(
                    'Periodo: $periodo',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (branch.isNotEmpty)
                  Text(
                    'Sucursal: $branch',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                for (final f in filters)
                  Text(
                    '${f.label}: ${f.value}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (user.isNotEmpty)
                  Text(
                    'Usuario: $user',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (moneda.isNotEmpty)
                  Text(
                    'Moneda: $moneda',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12.0),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: onExport,
                icon: const Icon(Icons.download, size: 16.0),
                label: const Text('Exportar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
