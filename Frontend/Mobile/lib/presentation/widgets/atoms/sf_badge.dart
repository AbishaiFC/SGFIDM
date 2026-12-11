// Ticket FL-F2-11 — Widget SfBadge.
// Refs: PWA atoms/badge; prioridades alta/media/baja y estados; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Variantes visuales del badge SfBadge.
enum SfBadgeVariant {
  primary,
  secondary,
  success,
  warning,
  error,
  info,
}

/// Tamaños del badge SfBadge.
enum SfBadgeSize {
  sm,
  md,
  lg,
}

/// Widget de badge reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra una etiqueta pequeña con color de variante, usada para estados,
/// prioridades o contadores. Cuando tiene [onPressed], el área táctil es
/// siempre ≥ 48 dp (Material Design).
///
/// Estados soportados:
/// - [enabled] (por defecto): badge interactivo si tiene onPressed.
/// - [disabled]: badge desaturado, no responde a taps.
class SfBadge extends StatelessWidget {
  const SfBadge({
    super.key,
    required this.label,
    this.variant = SfBadgeVariant.primary,
    this.size = SfBadgeSize.md,
    this.onPressed,
    this.icon,
    this.enabled = true,
  });

  /// Etiqueta mostrada en el badge (texto o número).
  final String label;

  /// Variante visual del badge.
  final SfBadgeVariant variant;

  /// Tamaño del badge.
  final SfBadgeSize size;

  /// Callback al presionar. Si es null, el badge es solo decorativo.
  final VoidCallback? onPressed;

  /// Ícono opcional mostrado junto a la etiqueta.
  final Widget? icon;

  /// Si el badge está habilitado.
  final bool enabled;

  bool get _isInteractive => enabled && onPressed != null;

  /// Tamaño de fuente según el tamaño del badge.
  double get _fontSize {
    switch (size) {
      case SfBadgeSize.sm:
        return 10;
      case SfBadgeSize.md:
        return 12;
      case SfBadgeSize.lg:
        return 14;
    }
  }

  /// Padding horizontal según el tamaño.
  double get _horizontalPadding {
    switch (size) {
      case SfBadgeSize.sm:
        return 6;
      case SfBadgeSize.md:
        return 8;
      case SfBadgeSize.lg:
        return 10;
    }
  }

  /// Padding vertical según el tamaño.
  double get _verticalPadding {
    switch (size) {
      case SfBadgeSize.sm:
        return 2;
      case SfBadgeSize.md:
        return 4;
      case SfBadgeSize.lg:
        return 6;
    }
  }

  /// Radio de borde según el tamaño.
  BorderRadius _borderRadius(BuildContext context) {
    return switch (size) {
      SfBadgeSize.sm => context.shape.radiusSm,
      SfBadgeSize.md => context.shape.radiusMd,
      SfBadgeSize.lg => context.shape.radiusLg,
    };
  }

  /// Tamaño del ícono según el tamaño del badge.
  double get _iconSize {
    switch (size) {
      case SfBadgeSize.sm:
        return 10;
      case SfBadgeSize.md:
        return 12;
      case SfBadgeSize.lg:
        return 14;
    }
  }

  /// Color de fondo según variante y estado.
  Color _backgroundColor(ColorScheme c) {
    if (!_isInteractive) return c.surfaceContainerHighest;
    switch (variant) {
      case SfBadgeVariant.primary:
        return c.primary;
      case SfBadgeVariant.secondary:
        return c.secondaryContainer;
      case SfBadgeVariant.success:
        return c.primaryContainer;
      case SfBadgeVariant.warning:
        return c.secondaryContainer;
      case SfBadgeVariant.error:
        return c.errorContainer;
      case SfBadgeVariant.info:
        return c.primaryContainer;
    }
  }

  /// Color del texto según variante y estado.
  Color _foregroundColor(ColorScheme c) {
    if (!_isInteractive) return c.onSurfaceVariant;
    switch (variant) {
      case SfBadgeVariant.primary:
        return c.onPrimary;
      case SfBadgeVariant.secondary:
        return c.onSecondaryContainer;
      case SfBadgeVariant.success:
        return c.onPrimaryContainer;
      case SfBadgeVariant.warning:
        return c.onSecondaryContainer;
      case SfBadgeVariant.error:
        return c.onErrorContainer;
      case SfBadgeVariant.info:
        return c.onPrimaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final interactive = _isInteractive;

    final badge = Container(
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPadding,
        vertical: _verticalPadding,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor(c),
        borderRadius: _borderRadius(context),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            IconTheme(
              data: IconThemeData(
                color: _foregroundColor(c),
                size: _iconSize,
              ),
              child: icon!,
            ),
            const SizedBox(width: 4),
          ],
          DefaultTextStyle(
            style: TextStyle(
              color: _foregroundColor(c),
              fontSize: _fontSize,
              fontWeight: FontWeight.w600,
            ),
            child: Text(label),
          ),
        ],
      ),
    );

    if (interactive) {
      // Garantizar target táctil mínimo 48 dp.
      return ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 48,
          minHeight: 48,
        ),
        child: GestureDetector(
          onTap: onPressed,
          child: badge,
        ),
      );
    }

    return badge;
  }
}
