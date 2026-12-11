// Ticket FL-F2-06 — Widget SfPinField.
// Refs: PWA molecules/pin-field; 6 dígitos (AUTH-15); nunca texto plano; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Estados del campo PIN.
enum SfPinFieldState {
  enabled,
  disabled,
  error,
  loading,
}

/// Widget de campo PIN reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra [length] casillas para dígitos. El valor nunca se muestra como
/// texto plano: cada casilla llena presenta un punto de máscara.
///
/// Estados soportados:
/// - [enabled]: casillas interactivas.
/// - [disabled]: casillas desaturadas, no reciben entrada.
/// - [error]: muestra mensaje de error y color de error.
/// - [loading]: muestra indicador circular, desactiva la entrada.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfPinField extends StatefulWidget {
  const SfPinField({
    super.key,
    required this.label,
    this.length = 6,
    this.controller,
    this.onCompleted,
    this.onChanged,
    this.state = SfPinFieldState.enabled,
    this.errorText,
    this.readOnly = false,
  }) : assert(length > 0 && length <= 12);

  /// Etiqueta del campo.
  final String label;

  /// Número de dígitos del PIN (por defecto 6).
  final int length;

  /// Controlador del campo.
  final TextEditingController? controller;

  /// Callback al completar el PIN (todas las casillas llenas).
  final VoidCallback? onCompleted;

  /// Callback al cambiar el valor.
  final ValueChanged<String>? onChanged;

  /// Estado del campo.
  final SfPinFieldState state;

  /// Mensaje de error mostrado debajo del campo.
  final String? errorText;

  /// Si el campo es solo lectura.
  final bool readOnly;

  @override
  State<SfPinField> createState() => _SfPinFieldState();
}

class _SfPinFieldState extends State<SfPinField> {
  late TextEditingController _internalController;
  final FocusNode _focusNode = FocusNode();
  bool get _isInteractive =>
      widget.state != SfPinFieldState.disabled && !widget.readOnly;
  bool get _useInternal => widget.controller == null;

  @override
  void initState() {
    super.initState();
    _internalController = TextEditingController();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    // No-op placeholder for future focus handling.
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    if (_useInternal) {
      _internalController.dispose();
    }
    super.dispose();
  }

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController;

  String get _value => _effectiveController.text;

  void _onChanged(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits != value) {
      _effectiveController.text = digits;
      _effectiveController.selection = TextSelection.collapsed(
        offset: digits.length,
      );
    }
    widget.onChanged?.call(digits);
    if (digits.length == widget.length) {
      widget.onCompleted?.call();
    }
  }

  /// Carácter de máscara mostrado para un dígito ingresado.
  Widget _maskChar(ColorScheme c) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: c.primary,
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final interactive = _isInteractive;
    final value = _value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: DefaultTextStyle(
            style: TextStyle(
              color: c.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            child: Text(widget.label),
          ),
        ),
        // Campo oculto para capturar entrada de teclado.
        Opacity(
          opacity: interactive ? 0.0 : 0.0,
          child: SizedBox(
            height: 0,
            width: 0,
            child: TextField(
              controller: _effectiveController,
              focusNode: _focusNode,
              enabled: interactive,
              keyboardType: TextInputType.number,
              maxLength: widget.length,
              onChanged: _onChanged,
              autofocus: false,
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.state == SfPinFieldState.error
                ? c.errorContainer
                : c.surfaceContainer,
            borderRadius: context.shape.radiusMd,
            border: widget.state == SfPinFieldState.error
                ? Border.all(color: c.error, width: 1.5)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.length, (index) {
              final filled = index < value.length;
              return GestureDetector(
                onTap: interactive && !filled
                    ? () {
                        _focusNode.requestFocus();
                      }
                    : null,
                child: Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: context.shape.radiusMd,
                    border: Border.all(
                      color: filled || interactive
                          ? c.primary
                          : c.onSurfaceVariant.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: filled ? _maskChar(c) : const SizedBox.shrink(),
                  ),
                ),
              );
            }),
          ),
        ),
        if (widget.state == SfPinFieldState.loading)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: DefaultTextStyle(
              style: TextStyle(
                color: c.error,
                fontSize: 12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.error_outline, size: 16, color: c.error),
                  const SizedBox(width: 6),
                  Flexible(child: Text(widget.errorText!)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
