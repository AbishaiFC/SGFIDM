// Ticket FL-F2-09 — Widget SfSelect.
// Refs: PWA molecules/select; selector por código + nombre (T2); bottom sheet en Android; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Estados del selector SfSelect.
enum SfSelectState {
  enabled,
  disabled,
  error,
  loading,
}

/// Un ítem seleccionable del widget SfSelect con código y nombre.
class SfSelectItem<T> {
  /// Código/valor del ítem.
  final T code;

  /// Nombre legible mostrado al usuario.
  final String label;

  const SfSelectItem({
    required this.code,
    required this.label,
  });
}

/// Widget de selector desplegable reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra el ítem seleccionado y abre un bottom sheet con la lista de opciones
/// al tocar. Los ítems nunca se muestran como texto plano de dominio.
///
/// Estados soportados:
/// - [enabled]: selector interactivo, abre el bottom sheet al tocar.
/// - [disabled]: selector desaturado, no responde a taps.
/// - [error]: muestra mensaje de error y color de error.
/// - [loading]: muestra indicador circular, desactiva la entrada.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfSelect<T> extends StatefulWidget {
  SfSelect({
    super.key,
    required this.label,
    required this.items,
    required this.selectedItem,
    required this.onItemSelected,
    this.state = SfSelectState.enabled,
    this.errorText,
    this.hintText,
    this.readOnly = false,
  }) {
    assert(items.isNotEmpty, 'Al menos un ítem es requerido.');
  }

  /// Etiqueta del selector.
  final String label;

  /// Lista de ítems disponibles para seleccionar.
  final List<SfSelectItem<T>> items;

  /// Ítem actualmente seleccionado.
  final SfSelectItem<T> selectedItem;

  /// Callback al seleccionar un ítem.
  final ValueChanged<SfSelectItem<T>> onItemSelected;

  /// Estado del selector.
  final SfSelectState state;

  /// Mensaje de error mostrado debajo del selector.
  final String? errorText;

  /// Texto de marcador de posición cuando no hay selección.
  final String? hintText;

  /// Si el selector es solo lectura.
  final bool readOnly;

  bool get _isInteractive => state != SfSelectState.disabled && !readOnly;

  @override
  State<SfSelect<T>> createState() => _SfSelectState<T>();
}

class _SfSelectState<T> extends State<SfSelect<T>> {
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final interactive = widget._isInteractive;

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
        GestureDetector(
          onTap: interactive ? _openBottomSheet : null,
          child: Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              color: _backgroundColor(c),
              borderRadius: context.shape.radiusMd,
              border: _border(c),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerLeft,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: interactive ? c.onSurface : c.onSurfaceVariant,
                      fontSize: 16,
                    ),
                    child: Text(
                      widget.selectedItem.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (widget.state == SfSelectState.loading)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.onSurfaceVariant,
                    ),
                  )
                else
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: c.onSurfaceVariant,
                    size: 20,
                  ),
              ],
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

  /// Abre un bottom sheet con la lista de ítems para seleccionar.
  void _openBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(context.shape.xl),
              topRight: Radius.circular(context.shape.xl),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 16),
              ListView.builder(
                shrinkWrap: true,
                itemCount: widget.items.length,
                itemBuilder: (BuildContext context, int index) {
                  final item = widget.items[index];
                  final isSelected = item.code == widget.selectedItem.code;
                  return ListTile(
                    title: Text(
                      item.label,
                      style: TextStyle(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      Navigator.pop(context);
                      widget.onItemSelected(item);
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    },
  );
}

  /// Color de fondo según estado.
  Color _backgroundColor(ColorScheme c) {
    switch (widget.state) {
      case SfSelectState.error:
        return c.errorContainer;
      case SfSelectState.loading:
        return c.surfaceContainer;
      case SfSelectState.disabled:
        return c.surfaceContainerHighest;
      case SfSelectState.enabled:
        return c.surfaceContainer;
    }
  }

  /// Color de borde según estado.
  BoxBorder? _border(ColorScheme c) {
    if (widget.state == SfSelectState.error) {
      return Border.all(color: c.error, width: 1.5);
    }
    return null;
  }
}
