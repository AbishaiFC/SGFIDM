// Ticket FL-F2-28 — Widget SfSidebar.
// Refs: PWA organisms/sidebar (248 px solo referencia visual); en Android NavigationDrawer, nunca sidebar fijo; SafeArea y back gesture.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Item de navegación para el sidebar.
class SfSidebarNavItem {
  const SfSidebarNavItem({
    required this.icon,
    required this.label,
    required this.route,
    this.group = 0,
  });

  final IconData icon;
  final String label;
  final String route;
  final int group;
}

/// Widget de sidebar reutilizable con API declarativa y Material 3 móvil.
///
/// En Android se implementa como NavigationDrawer con SafeArea y back gesture.
class SfSidebar extends StatelessWidget {
  const SfSidebar({
    super.key,
    this.nameNegocio = 'Mi negocio',
    this.nameUser = 'Ana López',
    this.initials = 'AL',
    this.rol = 'Administrador',
    this.items = const [],
    this.selectedRoute = '',
    this.onNav,
    this.onToggle,
    this.isIconOnly = false,
  });

  /// Nombre del negocio.
  final String nameNegocio;

  /// Nombre del usuario.
  final String nameUser;

  /// Iniciales del usuario.
  final String initials;

  /// Rol del usuario.
  final String rol;

  /// Items de navegación.
  final List<SfSidebarNavItem> items;

  /// Ruta seleccionada.
  final String selectedRoute;

  /// Callback de navegación.
  final ValueChanged<String>? onNav;

  /// Callback de toggle (expandir/colapsar).
  final VoidCallback? onToggle;

  /// Si está en modo icon-only.
  final bool isIconOnly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32.0,
                      height: 32.0,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(context.shape.md),
                      ),
                      child: Center(
                        child: Text(
                          'I',
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (!isIconOnly) ...[
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'INKO',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              nameNegocio,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          // Nav items
          ...items.map((item) {
            final isSelected = item.route == selectedRoute;
            return ListTile(
              leading: Icon(item.icon),
              title: isIconOnly ? null : Text(item.label),
              selected: isSelected,
              onTap: () => onNav?.call(item.route),
            );
          }),
          const Spacer(),
          const Divider(),
          // Footer with user
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16.0,
                  backgroundColor: colorScheme.primary,
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: 12.0,
                    ),
                  ),
                ),
                if (!isIconOnly) ...[
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nameUser,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          rol,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
