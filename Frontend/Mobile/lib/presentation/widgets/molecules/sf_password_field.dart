// Ticket FL-F2-05 — Widget SfPasswordField.
// Refs: PWA molecules/password-field; toggle de visibilidad; política 8/1 mayúscula/1 número; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Widget de campo de contraseña reutilizable con toggle de visibilidad.
///
/// Es un molécula que envuelve [SfTextField] y gestiona internamente el estado
/// de visibilidad del texto (oculto/mostrado).
///
/// Estados soportados (delegados a [SfTextField]):
/// - [enabled]: campo interactivo con color de variante.
/// - [disabled]: campo desaturado, no recibe entrada.
/// - [error]: muestra mensaje de error y color de error.
/// - [loading]: muestra indicador circular, desactiva la entrada.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfPasswordField extends StatefulWidget {
  const SfPasswordField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.state = SfTextFieldState.enabled,
    this.errorText,
    this.counterText,
    this.maxLength,
    this.readOnly = false,
  });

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

  /// Estado del campo.
  final SfTextFieldState state;

  /// Mensaje de error mostrado debajo del campo.
  final String? errorText;

  /// Texto del contador de caracteres.
  final String? counterText;

  /// Longitud máxima del texto.
  final int? maxLength;

  /// Si el campo es solo lectura.
  final bool readOnly;

  @override
  State<SfPasswordField> createState() => _SfPasswordFieldState();
}

class _SfPasswordFieldState extends State<SfPasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return SfTextField(
      label: widget.label,
      hintText: widget.hintText,
      controller: widget.controller,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      variant: SfTextFieldVariant.filled,
      state: widget.state,
      keyboardType: SfTextFieldKeyboardType.password,
      obscureText: _obscureText && !widget.readOnly,
      errorText: widget.errorText,
      counterText: widget.counterText,
      maxLength: widget.maxLength,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          size: 20,
        ),
        onPressed: widget.readOnly || widget.state == SfTextFieldState.disabled
            ? null
            : () {
                setState(() {
                  _obscureText = !_obscureText;
                });
              },
      ),
      readOnly: widget.readOnly,
    );
  }
}
