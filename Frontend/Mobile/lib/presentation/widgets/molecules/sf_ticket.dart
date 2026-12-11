// Ticket FL-F2-21 — Widget SfTicket.
// Refs: PWA molecules/ticket; B1 ticket 80 mm adaptativo 58 mm; leyenda T17; impresión nativa Android en FL-F5-07.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Widget de ticket (comprobante) reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra encabezado (empresa, sucursal, folio), cuerpo (child) y footer con total + leyenda.
class SfTicket extends StatelessWidget {
  const SfTicket({
    super.key,
    this.company = '',
    this.branch = '',
    this.folio = '',
    required this.total,
    this.showFooter = true,
    this.child,
  });

  /// Nombre de la empresa.
  final String company;

  /// Sucursal.
  final String branch;

  /// Folio del comprobante.
  final String folio;

  /// Total del comprobante.
  final String total;

  /// Si se muestra el footer con total y leyenda.
  final bool showFooter;

  /// Contenido del cuerpo del ticket.
  final Widget? child;

  String get _totalLine {
    final dots = '·' * 20;
    return 'TOTAL$dots$total';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: 'Comprobante',
      child: ExcludeSemantics(
        child: Container(
        width: 240.0,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: context.shape.radiusSm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (company.isNotEmpty)
              Column(
                children: [
                  Text(
                    company,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (branch.isNotEmpty)
                    Text(
                      branch,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  if (folio.isNotEmpty)
                    Text(
                      folio,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            if (child != null) ...[
              const SizedBox(height: 8.0),
              child!,
            ],
            if (showFooter) ...[
              const SizedBox(height: 8.0),
              Text(
                _totalLine,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4.0),
              Text(
                '"No válido como factura"',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

}

