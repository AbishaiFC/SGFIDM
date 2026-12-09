// Ticket FL-F2-13 — Widget SfProgress.
// Refs: PWA atoms/progress; lineal/circular.

import 'package:flutter/material.dart';

/// Tipo de progreso.
enum SfProgressType {
  determinate,
  indeterminate,
}

/// Widget de progreso reutilizable con API declarativa y Material 3 móvil.
///
/// Soporta progreso determinado (valor 0-100) e indeterminado.
class SfProgress extends StatelessWidget {
  const SfProgress({
    super.key,
    this.type = SfProgressType.determinate,
    this.value = 0.0,
    this.label = 'Progreso',
  });

  /// Tipo de progreso.
  final SfProgressType type;

  /// Valor del progreso (0-100) para tipo determinado.
  final double value;

  /// Etiqueta accesible.
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isDeterminate = type == SfProgressType.determinate;

    return Semantics(
      label: isDeterminate ? label : 'Progreso en curso',
      value: isDeterminate ? '${value.clamp(0, 100).toInt()}%' : null,
      child: Container(
        height: 4.0,
        decoration: BoxDecoration(
          color: colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(2.0),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2.0),
          child: LinearProgressIndicator(
            value: isDeterminate ? value.clamp(0, 100) / 100.0 : null,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          ),
        ),
      ),
    );
  }
}
