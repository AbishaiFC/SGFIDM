// Ticket FL-F2-24 — Widget SfPaginatedTable.
// Refs: PWA patterns/p2-paginated-table; en Android lista con scroll y carga paginada.

import 'package:flutter/material.dart';

/// Widget de tabla paginada reutilizable con API declarativa y Material 3 móvil.
///
/// En Android se implementa como lista con scroll y carga paginada.
class SfPaginatedTable<T> extends StatelessWidget {
  const SfPaginatedTable({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.pageSize = 5,
    this.page = 0,
    this.onPageChange,
    this.emptyMessage = 'Sin resultados',
  });

  /// Lista completa de items.
  final List<T> items;

  /// Builder para cada item.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Tamaño de página.
  final int pageSize;

  /// Página actual (0-based).
  final int page;

  /// Callback de cambio de página.
  final ValueChanged<int>? onPageChange;

  /// Mensaje cuando no hay items.
  final String emptyMessage;

  List<T> get _pageItems {
    final start = page * pageSize;
    final end = (start + pageSize).clamp(0, items.length);
    if (start >= items.length) return [];
    return items.sublist(start, end);
  }

  int get _totalPages {
    if (items.isEmpty) return 0;
    return (items.length / pageSize).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (items.isEmpty) {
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
        Expanded(
          child: ListView.builder(
            itemCount: _pageItems.length,
            itemBuilder: (context, index) {
              return itemBuilder(context, _pageItems[index], page * pageSize + index);
            },
          ),
        ),
        if (_totalPages > 1)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: page > 0
                      ? () => onPageChange?.call(page - 1)
                      : null,
                ),
                Text('${page + 1} / $_totalPages'),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: page < _totalPages - 1
                      ? () => onPageChange?.call(page + 1)
                      : null,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
