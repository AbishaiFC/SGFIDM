// Ticket FL-F2-26 — Widget SfTopBar.
// Refs: PWA molecules/top-bar; campana NOT-01 con badge; AppBar de Material 3.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Widget de barra superior reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra breadcrumbs y campo de búsqueda opcional.
class SfTopBar extends StatelessWidget {
  const SfTopBar({
    super.key,
    this.breadcrumbs = const ['SGFIDM'],
    this.showSearch = true,
    this.searchPlaceholder = 'Buscar…',
    this.onSearchChanged,
    this.notificationCount = 0,
    this.onNotificationTap,
  });

  /// Migas de navegación.
  final List<String> breadcrumbs;

  /// Si se muestra el campo de búsqueda.
  final bool showSearch;

  /// Placeholder del campo de búsqueda.
  final String searchPlaceholder;

  /// Callback de cambio en la búsqueda.
  final ValueChanged<String>? onSearchChanged;

  /// Contador de notificaciones (badge).
  final int notificationCount;

  /// Callback al tocar la campana de notificaciones.
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 64.0,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          // Breadcrumbs
          Expanded(
            child: Semantics(
              label: 'Migas de navegación',
              child: Row(
                children: [
                  for (int i = 0; i < breadcrumbs.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Text(
                          '/',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    Text(
                      breadcrumbs[i],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: i == breadcrumbs.length - 1
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                        fontWeight: i == breadcrumbs.length - 1
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Search
          if (showSearch)
            SizedBox(
              width: 200.0,
              child: TextField(
                decoration: InputDecoration(
                  hintText: searchPlaceholder,
                  prefixIcon: const Icon(Icons.search, size: 18.0),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(context.shape.md),
                  ),
                ),
                onChanged: onSearchChanged,
              ),
            ),
          const SizedBox(width: 8.0),
          // Notification bell
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: onNotificationTap,
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 4.0,
                  top: 4.0,
                  child: Container(
                    padding: const EdgeInsets.all(2.0),
                    decoration: BoxDecoration(
                      color: colorScheme.error,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16.0,
                      minHeight: 16.0,
                    ),
                    child: Text(
                      '$notificationCount',
                      style: TextStyle(
                        color: colorScheme.onError,
                        fontSize: 10.0,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
