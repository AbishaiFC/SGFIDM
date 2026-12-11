// Ticket FL-F2-27 — Widget SfSidebarItem.
// Refs: PWA molecules/sidebar-item; NavigationDrawerItem de Material 3 con rol y modo.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Variante visual del sidebar item.
enum SfSidebarVariant {
  defaultState,
  active,
  disabled,
}

/// Layout del sidebar item.
enum SfSidebarLayout {
  expanded,
  iconOnly,
}

/// Widget de item de navegación lateral reutilizable con API declarativa y Material 3 móvil.
class SfSidebarItem extends StatelessWidget {
  const SfSidebarItem({
    super.key,
    this.variant = SfSidebarVariant.defaultState,
    this.layout = SfSidebarLayout.expanded,
    required this.icon,
    required this.label,
    this.route = '',
    this.onNav,
  });

  /// Variante visual.
  final SfSidebarVariant variant;

  /// Layout (expanded o icon-only).
  final SfSidebarLayout layout;

  /// Ícono del item.
  final IconData icon;

  /// Etiqueta del item.
  final String label;

  /// Ruta de navegación.
  final String route;

  /// Callback de navegación.
  final ValueChanged<String>? onNav;

  bool get _isActive => variant == SfSidebarVariant.active;
  bool get _isDisabled => variant == SfSidebarVariant.disabled;
  bool get _isIconOnly => layout == SfSidebarLayout.iconOnly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isActive = _isActive;
    final isDisabled = _isDisabled;

    Color backgroundColor;
    Color foregroundColor;

    if (isActive) {
      backgroundColor = colorScheme.primaryContainer;
      foregroundColor = colorScheme.onPrimaryContainer;
    } else if (isDisabled) {
      backgroundColor = Colors.transparent;
      foregroundColor = colorScheme.onSurfaceVariant.withValues(alpha: 0.5);
    } else {
      backgroundColor = Colors.transparent;
      foregroundColor = colorScheme.onSurfaceVariant;
    }

    return Semantics(
      label: _isIconOnly ? label : null,
      button: true,
      enabled: !isDisabled,
      selected: isActive,
      child: InkWell(
        onTap: isDisabled ? null : () => onNav?.call(route),
        borderRadius: context.shape.radiusSm,
        child: Container(
          height: 38.0,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: context.shape.radiusSm,
          ),
          child: Row(
            mainAxisSize: _isIconOnly ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Icon(icon, size: 18.0, color: foregroundColor),
              if (!_isIconOnly) ...[
                const SizedBox(width: 10.0),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foregroundColor,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
