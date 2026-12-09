// Ticket FL-F2-25 — Widget SfAdminTable.
// Refs: PWA patterns/p3-admin-table; NO reutilizar como modelo de dominio; lista de registros.

import 'package:flutter/material.dart';

/// Widget de tabla administrativa reutilizable con API declarativa y Material 3 móvil.
///
/// En Android se implementa como lista de registros.
class SfAdminTable extends StatelessWidget {
  const SfAdminTable({
    super.key,
    required this.columns,
    required this.rows,
    this.pageSize = 10,
    this.page = 0,
    this.onAction,
    this.onSort,
    this.sortedColumn = '',
    this.emptyMessage = 'Sin registros',
  });

  /// Headers de las columnas.
  final List<String> columns;

  /// Filas de datos. Cada fila es un Map con claves correspondientes a columns.
  final List<Map<String, dynamic>> rows;

  /// Número de filas por página.
  final int pageSize;

  /// Página actual (0-based).
  final int page;

  /// Callback de acción de una fila (emite el id de la fila).
  final ValueChanged<String>? onAction;

  /// Callback de ordenamiento por columna.
  final ValueChanged<String>? onSort;

  /// Columna actualmente ordenada.
  final String sortedColumn;

  /// Mensaje cuando no hay filas.
  final String emptyMessage;

  List<Map<String, dynamic>> get _pageRows {
    final start = page * pageSize;
    final end = (start + pageSize).clamp(0, rows.length);
    if (start >= rows.length) return [];
    return rows.sublist(start, end);
  }

  int get _totalPages {
    if (rows.isEmpty) return 1;
    return (rows.length / pageSize).ceil().clamp(1, 999);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            emptyMessage,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            border: Border(
              bottom: BorderSide(color: colorScheme.outline, width: 1.0),
            ),
          ),
          child: Row(
            children: columns.map((col) {
              return Expanded(
                child: GestureDetector(
                  onTap: onSort != null ? () => onSort!(col) : null,
                  child: Row(
                    children: [
                      Text(
                        col.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (sortedColumn == col)
                        Icon(
                          Icons.arrow_upward,
                          size: 12.0,
                          color: colorScheme.onSurface,
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // Rows
        Expanded(
          child: ListView.builder(
            itemCount: _pageRows.length,
            itemBuilder: (context, index) {
              final row = _pageRows[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
                  ),
                ),
                child: Row(
                  children: columns.map((col) {
                    return Expanded(
                      child: Text(
                        '${row[col] ?? ''}',
                        style: theme.textTheme.bodySmall,
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ),
        // Pagination
        if (_totalPages > 1)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: page > 0
                      ? () => onAction?.call('prev')
                      : null,
                ),
                Text('${page + 1} / $_totalPages'),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: page < _totalPages - 1
                      ? () => onAction?.call('next')
                      : null,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
