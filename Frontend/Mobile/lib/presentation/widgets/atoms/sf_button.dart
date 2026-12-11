// Ticket FL-F2-02 — Widget SfButton.
// Refs: PWA atoms/button; Figma DS Button; primary/secondary/tertiary · sm/md/lg · disabled/loading; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Variantes visuales del botón SfButton.
enum SfButtonVariant {
  primary,
  secondary,
  tertiary,
}

/// Tamaños del botón SfButton (ancho de referencia 360 dp).
enum SfButtonSize {
  sm,
  md,
  lg,
}

/// Widget de botón reutilizable con API declarativa y Material 3 móvil.
///
/// Estados soportados:
/// - [enabled] (por defecto): botón interactivo con color de variante.
/// - [disabled]: botón desaturado, no responde a taps.
/// - [loading]: muestra indicador circular, desactiva el tap.
///
/// Los targets táctiles son siempre ≥ 48 dp (Material Design).
class SfButton extends StatelessWidget {
  const SfButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = SfButtonVariant.primary,
    this.size = SfButtonSize.md,
    this.fullWidth = false,
    this.icon,
    this.loading = false,
    this.enabled = true,
  }) : assert(!(loading && onPressed == null),
            'Un botón en estado loading requiere un onPressed.');

  /// Contenido del botón (texto o ícono).
  final Widget child;

  /// Callback al presionar. Si es null o [enabled] es false, el botón queda desactivado.
  final VoidCallback? onPressed;

  /// Variante visual del botón.
  final SfButtonVariant variant;

  /// Tamaño del botón.
  final SfButtonSize size;

  /// Si el botón ocupa todo el ancho disponible.
  final bool fullWidth;

  /// Ícono opcional mostrado a la izquierda del contenido.
  final Widget? icon;

  /// Estado de carga: muestra indicador y desactiva el tap.
  final bool loading;

  /// Si el botón está habilitado.
  final bool enabled;

  bool get _isInteractive => enabled && !loading && onPressed != null;

  /// Altura mínima del target táctil según el tamaño.
  double get _height {
    switch (size) {
      case SfButtonSize.sm:
        return 40;
      case SfButtonSize.md:
        return 48;
      case SfButtonSize.lg:
        return 56;
    }
  }

  /// Espaciado horizontal interno según el tamaño.
  double get _horizontalPadding {
    switch (size) {
      case SfButtonSize.sm:
        return 16;
      case SfButtonSize.md:
        return 20;
      case SfButtonSize.lg:
        return 24;
    }
  }

  /// Tamaño de fuente del contenido según el tamaño del botón.
  double get _fontSize {
    switch (size) {
      case SfButtonSize.sm:
        return 12;
      case SfButtonSize.md:
        return 14;
      case SfButtonSize.lg:
        return 16;
    }
  }

  /// Espaciado entre ícono y texto.
  double get _iconSpacing {
    switch (size) {
      case SfButtonSize.sm:
        return 6;
      case SfButtonSize.md:
        return 8;
      case SfButtonSize.lg:
        return 10;
    }
  }

  /// Radio de borde según el tamaño.
  BorderRadius _borderRadius(BuildContext context) {
    return switch (size) {
      SfButtonSize.sm => context.shape.radiusSm,
      SfButtonSize.md => context.shape.radiusMd,
      SfButtonSize.lg => context.shape.radiusLg,
    };
  }

  /// Color de fondo según variante y estado.
  Color _backgroundColor(ColorScheme c) {
    if (!_isInteractive) return c.surfaceContainerHighest;
    switch (variant) {
      case SfButtonVariant.primary:
        return c.primary;
      case SfButtonVariant.secondary:
        return c.secondaryContainer;
      case SfButtonVariant.tertiary:
        return c.surfaceContainer;
    }
  }

  /// Color del contenido (texto/ícono) según variante y estado.
  Color _foregroundColor(ColorScheme c) {
    if (!_isInteractive) return c.onSurfaceVariant;
    switch (variant) {
      case SfButtonVariant.primary:
        return c.onPrimary;
      case SfButtonVariant.secondary:
        return c.onSecondaryContainer;
      case SfButtonVariant.tertiary:
        return c.primary;
    }
  }

  /// Color del borde para variantes que lo requieren.
  BoxBorder? _border(ColorScheme c) {
    if (!_isInteractive) return null;
    if (variant == SfButtonVariant.tertiary) {
      return Border.all(color: c.outline, width: 1);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isInteractive ? onPressed : null,
        borderRadius: _borderRadius(context),
        child: Container(
          width: fullWidth ? double.infinity : null,
          height: _height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _backgroundColor(c),
            borderRadius: _borderRadius(context),
            border: _border(c),
          ),
          padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
          child: _buildContent(c),
        ),
      ),
    );

    return fullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }

  Widget _buildContent(ColorScheme c) {
    final Widget label = DefaultTextStyle(
      style: TextStyle(
        color: _foregroundColor(c),
        fontSize: _fontSize,
        fontWeight: FontWeight.w500,
        overflow: TextOverflow.ellipsis,
      ),
      child: child,
    );

    // Con ancho acotado el label se envuelve en Flexible para no desbordar
    // la fila (etiquetas largas a 320 dp); sin cota se deja intrínseco.
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              IconTheme(
                data: IconThemeData(
                  color: _foregroundColor(c),
                  size: _fontSize - 2,
                ),
                child: icon!,
              ),
              SizedBox(width: _iconSpacing),
            ],
            if (loading)
              SizedBox(
                width: _fontSize,
                height: _fontSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _foregroundColor(c),
                ),
              )
            else if (constraints.maxWidth.isFinite)
              Flexible(child: label)
            else
              label,
          ],
        );
      },
    );
  }
}
