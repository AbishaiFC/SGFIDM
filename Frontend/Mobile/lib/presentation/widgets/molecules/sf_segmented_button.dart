// Ticket FL-F2-08 — Widget SfSegmentedButton.
// Refs: PWA molecules/segmented-button; filtros Hoy/Semana/Mes; colapsable en 360 dp; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Estados del botón segmentado.
enum SfSegmentedButtonState {
  enabled,
  disabled,
}

/// Widget de botón segmentado reutilizable con API declarativa y Material 3 móvil.
///
/// Permite seleccionar una opción entre varios segmentos mutuamente excluyentes.
/// Cada segmento tiene una etiqueta y un valor asociado.
///
/// Estados soportados:
/// - [enabled]: segmento interactivo, selecciona al tocar.
/// - [disabled]: segmento desaturado, no responde a taps.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfSegmentedButton<T> extends StatelessWidget {
  SfSegmentedButton({
    super.key,
    required this.segments,
    required this.selectedValue,
    required this.onValueChanged,
    this.state = SfSegmentedButtonState.enabled,
    this.selectedLabelColor,
    this.unselectedLabelColor,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
  }) {
    assert(segments.isNotEmpty, 'Al menos un segmento es requerido.');
  }

  /// Lista de segmentos disponibles (etiqueta → valor).
  final List<SfSegment<T>> segments;

  /// Valor actualmente seleccionado.
  final T selectedValue;

  /// Callback al cambiar el valor seleccionado.
  final ValueChanged<T> onValueChanged;

  /// Estado del botón segmentado.
  final SfSegmentedButtonState state;

  /// Color del texto del segmento seleccionado.
  final Color? selectedLabelColor;

  /// Color del texto de los segmentos no seleccionados.
  final Color? unselectedLabelColor;

  /// Color de fondo del segmento seleccionado.
  final Color? selectedBackgroundColor;

  /// Color de fondo de los segmentos no seleccionados.
  final Color? unselectedBackgroundColor;

  bool get _isEnabled => state == SfSegmentedButtonState.enabled;

  /// Altura mínima del target táctil (Material Design ≥ 48 dp).
  double get _height => 48;

  /// Radio de borde del contenedor y de los extremos.
  BorderRadius _borderRadius(BuildContext context) =>
      context.shape.radiusMd;

  /// Color de fondo del segmento según su estado de selección.
  Color _segmentColor(ColorScheme c, bool isSelected) {
    if (isSelected) {
      return selectedBackgroundColor ?? c.primaryContainer;
    }
    return unselectedBackgroundColor ?? c.surfaceContainer;
  }

  /// Color del texto del segmento según su estado de selección.
  Color _labelColor(ColorScheme c, bool isSelected) {
    if (isSelected) {
      return selectedLabelColor ?? c.onPrimaryContainer;
    }
    return unselectedLabelColor ?? c.onSurfaceVariant;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      height: _height,
      decoration: BoxDecoration(
        color: c.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: _borderRadius(context),
      ),
      child: Row(
        children: List.generate(segments.length, (index) {
          final segment = segments[index];
          final isSelected = segment.value == selectedValue;

          return Expanded(
            flex: 1,
            child: GestureDetector(
              onTap: _isEnabled
                  ? () => onValueChanged(segment.value)
                  : null,
              child: Container(
                height: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? _segmentColor(c, true) : Colors.transparent,
                  borderRadius: index == 0
                      ? BorderRadius.only(
                          topLeft: _borderRadius(context).topLeft,
                          bottomLeft: _borderRadius(context).bottomLeft,
                        )
                    : index == segments.length - 1
                        ? BorderRadius.only(
                            topRight: _borderRadius(context).topRight,
                            bottomRight: _borderRadius(context).bottomRight,
                          )
                        : null,
                ),
                child: DefaultTextStyle(
                  style: TextStyle(
                    color: _labelColor(c, isSelected),
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  child: Text(segment.label),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Un segmento del botón segmentado con etiqueta y valor asociado.
class SfSegment<T> {
  /// Etiqueta mostrada en el segmento.
  final String label;

  /// Valor asociado al segmento.
  final T value;

  const SfSegment({
    required this.label,
    required this.value,
  });
}
