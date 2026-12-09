// Ticket FL-F2-12 — Widget SfAvatar.
// Refs: PWA atoms/avatar; iniciales del EMP-XXX.

import 'package:flutter/material.dart';

/// Tamaños del avatar SfAvatar.
enum SfAvatarSize {
  sm,
  md,
}

/// Widget de avatar reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra las iniciales del usuario sobre un fondo primary.
/// Soporta accesibilidad mediante [ariaLabel].
class SfAvatar extends StatelessWidget {
  const SfAvatar({
    super.key,
    this.size = SfAvatarSize.md,
    this.initials = 'CM',
    this.ariaLabel = '',
  });

  /// Tamaño del avatar (sm: 32×32, md: 40×40).
  final SfAvatarSize size;

  /// Iniciales a mostrar (máximo 2 caracteres).
  final String initials;

  /// Etiqueta accesible. Si está vacía, el avatar es decorativo (aria-hidden).
  final String ariaLabel;

  double get _dimension => size == SfAvatarSize.sm ? 32.0 : 40.0;

  double get _radius => size == SfAvatarSize.sm ? 16.0 : 20.0;

  double get _fontSize => size == SfAvatarSize.sm ? 12.0 : 14.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDecorative = ariaLabel.isEmpty;

    return Semantics(
      label: isDecorative ? null : ariaLabel,
      image: !isDecorative,
      child: Container(
        width: _dimension,
        height: _dimension,
        decoration: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(_radius),
        ),
        alignment: Alignment.center,
        child: ExcludeSemantics(
          child: Text(
            initials.toUpperCase(),
            style: TextStyle(
              color: colorScheme.onPrimary,
              fontSize: _fontSize,
              fontWeight: FontWeight.w600,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
