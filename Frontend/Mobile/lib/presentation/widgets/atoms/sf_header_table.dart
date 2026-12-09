// Ticket FL-F2-22 — Widget SfHeaderTable.
// Refs: PWA atoms/header-table; oculto en 360 dp, sustituido por cabecera de tarjeta.

import 'package:flutter/material.dart';

/// Estado de ordenamiento.
enum SfSortState {
  none,
  asc,
  desc,
}

/// Widget de cabecera de tabla reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra título y toggle de ordenamiento opcional.
class SfHeaderTable extends StatefulWidget {
  const SfHeaderTable({
    super.key,
    required this.title,
    this.icon = false,
    this.initialSort = SfSortState.none,
    this.onSortChange,
  });

  /// Título de la columna.
  final String title;

  /// Si se muestra el toggle de ordenamiento.
  final bool icon;

  /// Estado inicial de ordenamiento.
  final SfSortState initialSort;

  /// Callback de cambio de ordenamiento.
  final ValueChanged<SfSortState>? onSortChange;

  @override
  State<SfHeaderTable> createState() => _SfHeaderTableState();
}

class _SfHeaderTableState extends State<SfHeaderTable> {
  late SfSortState _sortState;

  @override
  void initState() {
    super.initState();
    _sortState = widget.initialSort == SfSortState.none
        ? SfSortState.asc
        : widget.initialSort;
  }

  void _onToggle() {
    final next = _sortState == SfSortState.asc
        ? SfSortState.desc
        : SfSortState.asc;
    setState(() => _sortState = next);
    widget.onSortChange?.call(next);
  }

  IconData get _toggleIcon =>
      _sortState == SfSortState.asc ? Icons.arrow_upward : Icons.arrow_downward;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: widget.title,
      child: ExcludeSemantics(
        child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.icon) ...[
            const SizedBox(width: 4.0),
            IconButton(
              icon: Icon(_toggleIcon, size: 16.0),
              onPressed: _onToggle,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'Ordenar por ${widget.title}',
            ),
          ],
        ],
      ),
    ),
  );
}

}
