// Ticket FL-F2-07 — Widget SfCheckbox.
// Refs: PWA atoms/checkbox; estados idle/error/success; área táctil 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Estados del checkbox SfCheckbox.
enum SfCheckboxState {
  idle,
  error,
  success,
}

/// Widget de casilla de verificación reutilizable con API declarativa y Material 3 móvil.
///
/// Estados soportados:
/// - [idle]: casilla desmarcada o marcada sin estado especial.
/// - [error]: casilla con color de error y mensaje opcional.
/// - [success]: casilla con color de éxito.
///
/// El área táctil es siempre ≥ 48 dp (Material Design).
class SfCheckbox extends StatefulWidget {
  const SfCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.state = SfCheckboxState.idle,
    this.errorText,
    this.size = 24,
  }) : assert(size > 0 && size <= 48);

  /// Valor actual del checkbox.
  final bool value;

  /// Callback al cambiar el valor.
  final ValueChanged<bool>? onChanged;

  /// Etiqueta opcional mostrada junto al checkbox.
  final String? label;

  /// Estado del checkbox.
  final SfCheckboxState state;

  /// Mensaje de error mostrado cuando [state] es [error].
  final String? errorText;

  /// Tamaño del checkbox en dp (por defecto 24).
  final double size;

  @override
  State<SfCheckbox> createState() => _SfCheckboxState();
}

class _SfCheckboxState extends State<SfCheckbox> {
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final interactive = widget.onChanged != null;

    final checkbox = GestureDetector(
      onTap: interactive
          ? () => widget.onChanged?.call(!widget.value)
          : null,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: _backgroundColor(c),
            borderRadius: context.shape.radiusSm,
            border: _border(c),
          ),
          child: Center(
            child: widget.value
                ? Icon(
                    Icons.check,
                    size: widget.size - 8,
                    color: _checkColor(c),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );

    if (widget.label != null ||
        (widget.state == SfCheckboxState.error && widget.errorText != null)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          checkbox,
          const SizedBox(width: 12),
          Flexible(
            child: DefaultTextStyle(
              style: TextStyle(
                color: _labelColor(c),
                fontSize: 14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (widget.label != null) ...<Widget>[
                    Flexible(child: Text(widget.label!)),
                  ],
                  if (widget.state == SfCheckboxState.error &&
                      widget.errorText != null) ...<Widget>[
                    if (widget.label != null) const SizedBox(width: 8),
                    Flexible(child: Text(widget.errorText!)),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    return checkbox;
  }

  /// Color de fondo según estado.
  Color _backgroundColor(ColorScheme c) {
    switch (widget.state) {
      case SfCheckboxState.error:
        return c.errorContainer;
      case SfCheckboxState.success:
        return c.primaryContainer;
      case SfCheckboxState.idle:
        return widget.value ? c.primary : c.surface;
    }
  }

  /// Color de borde según estado.
  BoxBorder? _border(ColorScheme c) {
    switch (widget.state) {
      case SfCheckboxState.error:
        return Border.all(color: c.error, width: 1.5);
      case SfCheckboxState.success:
        return Border.all(color: c.primary, width: 1);
      case SfCheckboxState.idle:
        return Border.all(
          color: widget.value ? c.primary : c.outline,
          width: 1,
        );
    }
  }

  /// Color del ícono de check según estado.
  Color _checkColor(ColorScheme c) {
    switch (widget.state) {
      case SfCheckboxState.error:
        return c.onErrorContainer;
      case SfCheckboxState.success:
        return c.onPrimaryContainer;
      case SfCheckboxState.idle:
        return c.onPrimary;
    }
  }

  /// Color del etiquetado según estado.
  Color _labelColor(ColorScheme c) {
    switch (widget.state) {
      case SfCheckboxState.error:
        return c.error;
      case SfCheckboxState.success:
        return c.primary;
      case SfCheckboxState.idle:
        return c.onSurfaceVariant;
    }
  }
}
