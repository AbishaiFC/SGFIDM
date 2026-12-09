// Ticket FL-F2-23 — Widget SfRowTable.
// Refs: PWA atoms/row-table; fila convertida en tarjeta/lista en Android.

import 'package:flutter/material.dart';

/// Variante de fila SfRowTable.
enum SfRowTableVariant {
  odd,
  even,
}

/// Widget de fila de tabla reutilizable con API declarativa y Material 3 móvil.
///
/// En Android se convierte en tarjeta/lista.
class SfRowTable extends StatelessWidget {
  const SfRowTable({
    super.key,
    this.variant = SfRowTableVariant.odd,
    this.selected = false,
    this.disabled = false,
    required this.child,
  });

  /// Variante de la fila (odd/even).
  final SfRowTableVariant variant;

  /// Si la fila está seleccionada.
  final bool selected;

  /// Si la fila está deshabilitada.
  final bool disabled;

  /// Contenido de la fila.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isEven = variant == SfRowTableVariant.even;

    Color backgroundColor;
    if (selected) {
      backgroundColor = colorScheme.primaryContainer;
    } else if (isEven) {
      backgroundColor = colorScheme.surfaceContainerHighest;
    } else {
      backgroundColor = colorScheme.surface;
    }

    return Semantics(
      selected: selected,
      enabled: !disabled,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border(
            bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
          ),
        ),
        child: Opacity(
          opacity: disabled ? 0.5 : 1.0,
          child: child,
        ),
      ),
    );
  }
}
