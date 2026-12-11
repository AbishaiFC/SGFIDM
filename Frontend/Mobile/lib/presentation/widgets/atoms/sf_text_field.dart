// Ticket FL-F2-04 — Widget SfTextField.
// Refs: PWA atoms/text-field; etiqueta, placeholder, contador y error; teclado móvil; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Tipo de teclado móvil para el campo de texto.
enum SfTextFieldKeyboardType {
  text,
  email,
  number,
  phone,
  password,
  url,
}

/// Variante visual del campo de texto.
enum SfTextFieldVariant {
  filled,
  outlined,
}

/// Estados del campo de texto.
enum SfTextFieldState {
  enabled,
  disabled,
  error,
  loading,
}

/// Widget de campo de texto reutilizable con API declarativa y Material 3 móvil.
///
/// Estados soportados:
/// - [enabled]: campo interactivo con color de variante.
/// - [disabled]: campo desaturado, no recibe entrada.
/// - [error]: muestra mensaje de error y color de error.
/// - [loading]: muestra indicador circular, desactiva la entrada.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfTextField extends StatelessWidget {
  const SfTextField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.variant = SfTextFieldVariant.filled,
    this.state = SfTextFieldState.enabled,
    this.keyboardType = SfTextFieldKeyboardType.text,
    this.obscureText = false,
    this.errorText,
    this.counterText,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.readOnly = false,
  }) : assert(maxLines == null || maxLines > 0),
       assert(!(state == SfTextFieldState.loading && readOnly),
             'Un campo en estado loading no puede ser readOnly.');

  /// Etiqueta del campo.
  final String label;

  /// Texto de marcador de posición (placeholder).
  final String? hintText;

  /// Controlador del campo.
  final TextEditingController? controller;

  /// Callback al cambiar el texto.
  final ValueChanged<String>? onChanged;

  /// Callback al enviar el texto.
  final ValueChanged<String>? onSubmitted;

  /// Variante visual del campo.
  final SfTextFieldVariant variant;

  /// Estado del campo.
  final SfTextFieldState state;

  /// Tipo de teclado móvil.
  final SfTextFieldKeyboardType keyboardType;

  /// Si el texto se oculta (contraseña).
  final bool obscureText;

  /// Mensaje de error mostrado debajo del campo.
  final String? errorText;

  /// Texto del contador de caracteres.
  final String? counterText;

  /// Número máximo de líneas.
  final int? maxLines;

  /// Longitud máxima del texto.
  final int? maxLength;

  /// Ícono opcional al inicio del campo.
  final Widget? prefixIcon;

  /// Ícono opcional al final del campo.
  final Widget? suffixIcon;

  /// Si el campo es solo lectura.
  final bool readOnly;

  bool get _isInteractive => state != SfTextFieldState.disabled && !readOnly;

  /// Altura mínima del target táctil (Material Design ≥ 48 dp).
  double get _height => 56;

  /// Radio de borde del campo.
  BorderRadius _borderRadius(BuildContext context) =>
      context.shape.radiusMd;

  /// Color de fondo según variante y estado.
  Color _backgroundColor(ColorScheme c) {
    if (state == SfTextFieldState.disabled) return c.surfaceContainerHighest;
    if (state == SfTextFieldState.error) return c.errorContainer;
    switch (variant) {
      case SfTextFieldVariant.filled:
        return c.surfaceContainer;
      case SfTextFieldVariant.outlined:
        return c.surface;
    }
  }

  /// Color del borde según variante y estado.
  BoxBorder? _border(ColorScheme c) {
    if (variant == SfTextFieldVariant.outlined) {
      if (state == SfTextFieldState.error) {
        return Border.all(color: c.error, width: 1.5);
      }
      return Border.all(color: c.outline, width: 1);
    }
    return null;
  }

  /// Color del texto de la etiqueta según estado.
  Color _labelColor(ColorScheme c) {
    if (state == SfTextFieldState.error) return c.error;
    if (state == SfTextFieldState.disabled) return c.onSurfaceVariant;
    switch (variant) {
      case SfTextFieldVariant.filled:
        return c.onSurfaceVariant;
      case SfTextFieldVariant.outlined:
        return c.onSurfaceVariant;
    }
  }

  /// Color del ícono de prefijo según estado.
  Color _iconColor(ColorScheme c) {
    if (state == SfTextFieldState.error) return c.error;
    if (state == SfTextFieldState.disabled) return c.onSurfaceVariant;
    switch (variant) {
      case SfTextFieldVariant.filled:
        return c.onSurfaceVariant;
      case SfTextFieldVariant.outlined:
        return c.onSurfaceVariant;
    }
  }

  /// Mapa del tipo de teclado móvil a [TextInputType].
  TextInputType _textInputType(SfTextFieldKeyboardType type) {
    switch (type) {
      case SfTextFieldKeyboardType.text:
        return TextInputType.text;
      case SfTextFieldKeyboardType.email:
        return TextInputType.emailAddress;
      case SfTextFieldKeyboardType.number:
        return TextInputType.number;
      case SfTextFieldKeyboardType.phone:
        return TextInputType.phone;
      case SfTextFieldKeyboardType.password:
        return TextInputType.visiblePassword;
      case SfTextFieldKeyboardType.url:
        return TextInputType.url;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final interactive = _isInteractive;

    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: DefaultTextStyle(
            style: TextStyle(
              color: _labelColor(c),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            child: Text(label),
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: interactive ? null : null,
            borderRadius: _borderRadius(context),
            child: Container(
              width: double.infinity,
              height: _height,
              decoration: BoxDecoration(
                color: _backgroundColor(c),
                borderRadius: _borderRadius(context),
                border: _border(c),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: <Widget>[
                  if (prefixIcon != null) ...<Widget>[
                    IconTheme(
                      data: IconThemeData(
                        color: _iconColor(c),
                        size: 20,
                      ),
                      child: prefixIcon!,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: interactive ? onChanged : null,
                      onSubmitted: interactive ? onSubmitted : null,
                      keyboardType: _textInputType(keyboardType),
                      obscureText: obscureText && !readOnly,
                      readOnly: readOnly,
                      enabled: interactive,
                      maxLines: maxLines,
                      maxLength: maxLength,
                      style: TextStyle(
                        color: interactive ? c.onSurface : c.onSurfaceVariant,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        hintText: hintText,
                        hintStyle: TextStyle(
                          color: c.onSurfaceVariant.withValues(alpha: 0.5),
                          fontSize: 16,
                        ),
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (state == SfTextFieldState.loading)
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _iconColor(c),
                      ),
                    )
                  else if (suffixIcon != null) ...<Widget>[
                    IconTheme(
                      data: IconThemeData(
                        color: _iconColor(c),
                        size: 20,
                      ),
                      child: suffixIcon!,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (errorText != null || counterText != null) ...<Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: DefaultTextStyle(
              style: TextStyle(
                color: errorText != null ? c.error : c.onSurfaceVariant,
                fontSize: 12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (errorText != null) ...<Widget>[
                    Icon(Icons.error_outline, size: 16, color: c.error),
                    const SizedBox(width: 6),
                    Flexible(child: Text(errorText!)),
                  ],
                  if (counterText != null) ...<Widget>[
                    if (errorText != null) const Spacer(),
                    Text(counterText!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );

    return field;
  }
}
