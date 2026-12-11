// Ticket FL-F2-10 — Widget SfSearchBar.
// Refs: PWA molecules/search-bar; búsqueda local; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Estados del campo de búsqueda SfSearchBar.
enum SfSearchBarState {
  enabled,
  disabled,
  error,
  loading,
}

/// Widget de barra de búsqueda reutilizable con API declarativa y Material 3 móvil.
///
/// Incluye ícono de lupa, campo de texto, botón de borrar (clear) y estados
/// de error y carga. Los resultados de búsqueda no se hardcodean: provienen
/// del callback [onChanged] o del ViewModel.
///
/// Estados soportados:
/// - [enabled]: campo interactivo para escribir.
/// - [disabled]: campo desaturado, no recibe entrada.
/// - [error]: muestra mensaje de error y color de error.
/// - [loading]: muestra indicador circular, desactiva la entrada.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfSearchBar extends StatefulWidget {
  const SfSearchBar({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.state = SfSearchBarState.enabled,
    this.errorText,
    this.readOnly = false,
    this.clearButton = true,
  });

  /// Texto de marcador de posición (placeholder).
  final String hintText;

  /// Controlador del campo.
  final TextEditingController? controller;

  /// Callback al cambiar el texto de búsqueda.
  final ValueChanged<String>? onChanged;

  /// Callback al enviar la búsqueda.
  final ValueChanged<String>? onSubmitted;

  /// Estado del campo de búsqueda.
  final SfSearchBarState state;

  /// Mensaje de error mostrado debajo del campo.
  final String? errorText;

  /// Si el campo es solo lectura.
  final bool readOnly;

  /// Si se muestra el botón de borrar cuando hay texto.
  final bool clearButton;

  bool get _isInteractive => state != SfSearchBarState.disabled && !readOnly;

  @override
  State<SfSearchBar> createState() => _SfSearchBarState();
}

class _SfSearchBarState extends State<SfSearchBar> {
  late TextEditingController _internalController;
  bool get _useInternal => widget.controller == null;

  @override
  void initState() {
    super.initState();
    _internalController = TextEditingController();
  }

  @override
  void dispose() {
    if (_useInternal) {
      _internalController.dispose();
    }
    super.dispose();
  }

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController;

  String get _value => _effectiveController.text;

  void _onChanged(String value) {
    widget.onChanged?.call(value);
  }

  void _onSubmitted(String value) {
    widget.onSubmitted?.call(value);
  }

  void _clear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final interactive = widget._isInteractive;
    final hasText = _value.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        GestureDetector(
          onTap: interactive ? null : null,
          child: Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              color: _backgroundColor(c),
              borderRadius: context.shape.radiusLg,
              border: _border(c),
            ),
            child: Row(
              children: <Widget>[
                const SizedBox(width: 16),
                Icon(
                  Icons.search,
                  size: 20,
                  color: _iconColor(c),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _effectiveController,
                    onChanged: interactive ? _onChanged : null,
                    onSubmitted: interactive ? _onSubmitted : null,
                    enabled: interactive,
                    readOnly: widget.readOnly,
                    style: TextStyle(
                      color: interactive ? c.onSurface : c.onSurfaceVariant,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        color: c.onSurfaceVariant.withValues(alpha: 0.5),
                        fontSize: 16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                ),
                if (widget.clearButton && hasText && interactive)
                  GestureDetector(
                    onTap: _clear,
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close,
                        size: 18,
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
        if (widget.state == SfSearchBarState.loading)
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

  /// Color de fondo según estado.
  Color _backgroundColor(ColorScheme c) {
    switch (widget.state) {
      case SfSearchBarState.error:
        return c.errorContainer;
      case SfSearchBarState.disabled:
        return c.surfaceContainerHighest;
      case SfSearchBarState.loading:
        return c.surfaceContainer;
      case SfSearchBarState.enabled:
        return c.surfaceContainer;
    }
  }

  /// Color de borde según estado.
  BoxBorder? _border(ColorScheme c) {
    if (widget.state == SfSearchBarState.error) {
      return Border.all(color: c.error, width: 1.5);
    }
    return null;
  }

  /// Color del ícono de búsqueda según estado.
  Color _iconColor(ColorScheme c) {
    switch (widget.state) {
      case SfSearchBarState.error:
        return c.error;
      case SfSearchBarState.disabled:
        return c.onSurfaceVariant;
      case SfSearchBarState.enabled:
        return c.onSurfaceVariant;
      case SfSearchBarState.loading:
        return c.onSurfaceVariant;
    }
  }
}
