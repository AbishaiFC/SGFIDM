// Ticket FL-F2-03 — Widget SfIconButton.
// Refs: PWA atoms/icon-button; iconos Lucide del app.config.ts; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Variantes visuales del botón SfIconButton.
enum SfIconButtonVariant {
  primary,
  secondary,
  tertiary,
}

/// Tamaños del botón SfIconButton (360 dp de ancho de referencia).
enum SfIconButtonSize {
  sm,
  md,
  lg,
}

/// Widget de botón de ícono reutilizable con API declarativa y Material 3 móvil.
///
/// Estados soportados:
/// - [enabled] (por defecto): botón interactivo con color de variante.
/// - [disabled]: botón desaturado, no responde a taps.
/// - [loading]: muestra indicador circular, desactiva el tap.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfIconButton extends StatelessWidget {
  const SfIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.variant = SfIconButtonVariant.primary,
    this.size = SfIconButtonSize.md,
    this.tooltip,
    this.loading = false,
    this.enabled = true,
  }) : assert(!(loading && onPressed == null),
            'Un botón de ícono en estado loading requiere un onPressed.');

  /// Ícono mostrado en el botón.
  final Widget icon;

  /// Callback al presionar. Si es null o [enabled] es false, el botón queda desactivado.
  final VoidCallback? onPressed;

  /// Variante visual del botón.
  final SfIconButtonVariant variant;

  /// Tamaño del botón.
  final SfIconButtonSize size;

  /// Tooltip mostrado al mantener presionado (solo en modo interactivo).
  final String? tooltip;

  /// Estado de carga: muestra indicador y desactiva el tap.
  final bool loading;

  /// Si el botón está habilitado.
  final bool enabled;

  bool get _isInteractive => enabled && !loading && onPressed != null;

  /// Tamaño visual del contenedor del botón.
  double get _buttonSize {
    switch (size) {
      case SfIconButtonSize.sm:
        return 40;
      case SfIconButtonSize.md:
        return 48;
      case SfIconButtonSize.lg:
        return 56;
    }
  }

  /// Tamaño del ícono dentro del botón.
  double get _iconDisplaySize {
    switch (size) {
      case SfIconButtonSize.sm:
        return 20;
      case SfIconButtonSize.md:
        return 24;
      case SfIconButtonSize.lg:
        return 28;
    }
  }

  /// Radio de borde según el tamaño.
  BorderRadius _borderRadius(BuildContext context) {
    return switch (size) {
      SfIconButtonSize.sm => context.shape.radiusMd,
      SfIconButtonSize.md => context.shape.radiusLg,
      SfIconButtonSize.lg => context.shape.radiusLg,
    };
  }

  /// Color de fondo según variante y estado.
  Color _backgroundColor(ColorScheme c) {
    if (!_isInteractive) return c.surfaceContainerHighest;
    switch (variant) {
      case SfIconButtonVariant.primary:
        return c.primary;
      case SfIconButtonVariant.secondary:
        return c.secondaryContainer;
      case SfIconButtonVariant.tertiary:
        return c.surfaceContainer;
    }
  }

  /// Color del ícono según variante y estado.
  Color _foregroundColor(ColorScheme c) {
    if (!_isInteractive) return c.onSurfaceVariant;
    switch (variant) {
      case SfIconButtonVariant.primary:
        return c.onPrimary;
      case SfIconButtonVariant.secondary:
        return c.onSecondaryContainer;
      case SfIconButtonVariant.tertiary:
        return c.primary;
    }
  }

  /// Color del borde para variantes que lo requieren.
  BoxBorder? _border(ColorScheme c) {
    if (!_isInteractive) return null;
    if (variant == SfIconButtonVariant.tertiary) {
      return Border.all(color: c.outline, width: 1);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final size = _buttonSize;

    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isInteractive ? onPressed : null,
        borderRadius: _borderRadius(context),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _backgroundColor(c),
            borderRadius: _borderRadius(context),
            border: _border(c),
          ),
          child: _buildContent(c),
        ),
      ),
    );

    // Garantizar target táctil mínimo 48 dp incluso en tamaño sm.
    if (size < 48) {
      final buttonWithTarget = SizedBox(
        width: 48,
        height: 48,
        child: Center(child: button),
      );
      if (tooltip != null) {
        return Tooltip(message: tooltip!, child: buttonWithTarget);
      }
      return buttonWithTarget;
    }

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }

  Widget _buildContent(ColorScheme c) {
    if (loading) {
      return SizedBox(
        width: _iconDisplaySize,
        height: _iconDisplaySize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: _foregroundColor(c),
        ),
      );
    }
    return IconTheme(
      data: IconThemeData(
        color: _foregroundColor(c),
        size: _iconDisplaySize,
      ),
      child: icon,
    );
  }
}
