// Ticket FL-F2-14 — Widget SfTooltip.
// Refs: PWA atoms/tooltip; en Android sustituir hover por long-press accesible.

import 'package:flutter/material.dart';

/// Widget de tooltip reutilizable con API declarativa y Material 3 móvil.
///
/// En Android se activa mediante long-press (accesible).
class SfTooltip extends StatelessWidget {
  const SfTooltip({
    super.key,
    required this.message,
    required this.child,
    this.visible = false,
  });

  /// Mensaje del tooltip.
  final String message;

  /// Widget hijo que activa el tooltip.
  final Widget child;

  /// Si el tooltip es visible por defecto.
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      child: child,
    );
  }
}
