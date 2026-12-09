// Ticket FL-F2-15 — Widget SfDivider.
// Refs: PWA atoms/divider; separador de listas.

import 'package:flutter/material.dart';

/// Widget de divisor reutilizable con API declarativa y Material 3 móvil.
///
/// Soporta orientación horizontal (por defecto) y vertical.
class SfDivider extends StatelessWidget {
  const SfDivider({
    super.key,
    this.vertical = false,
    this.thickness = 1.0,
    this.color,
    this.indent = 0.0,
    this.endIndent = 0.0,
  });

  /// Si el divisor es vertical.
  final bool vertical;

  /// Grosor del divisor.
  final double thickness;

  /// Color del divisor. Por defecto outlineVariant.
  final Color? color;

  /// Indentación inicial.
  final double indent;

  /// Indentación final.
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dividerColor = color ?? colorScheme.outlineVariant;

    if (vertical) {
      return VerticalDivider(
        thickness: thickness,
        color: dividerColor,
        indent: indent,
        endIndent: endIndent,
      );
    }

    return Divider(
      thickness: thickness,
      color: dividerColor,
      indent: indent,
      endIndent: endIndent,
    );
  }
}
