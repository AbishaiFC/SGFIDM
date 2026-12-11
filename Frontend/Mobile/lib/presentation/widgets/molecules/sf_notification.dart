// Ticket FL-F2-20 — Widget SfNotification.
// Refs: PWA molecules/notification; prioridad, leída y descartable; lista desplazable.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Variantes de notificación SfNotification.
enum SfNotificationVariant {
  alta,
  media,
  baja,
  exito,
}

/// Widget de notificación reutilizable con API declarativa y Material 3 móvil.
///
/// Muestra barra de acento, eyebrow, mensaje, enlace de detalle y botón de cierre.
class SfNotification extends StatelessWidget {
  const SfNotification({
    super.key,
    this.variant = SfNotificationVariant.alta,
    this.eyebrow = '',
    this.message = '',
    this.detailLabel = 'Ver detail →',
    this.onDetail,
    this.onClose,
  });

  /// Variante de la notificación.
  final SfNotificationVariant variant;

  /// Texto del eyebrow. Si está vacío, se usa el default por variante.
  final String eyebrow;

  /// Mensaje de la notificación.
  final String message;

  /// Etiqueta del enlace de detalle.
  final String detailLabel;

  /// Callback del enlace de detalle.
  final VoidCallback? onDetail;

  /// Callback de cierre.
  final VoidCallback? onClose;

  /// Acento lateral por prioridad (spec §04.2.7): error / warning / info /
  /// success. `tertiary` ya no se usa: el DS no define ese rol.
  Color _accentColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    switch (variant) {
      case SfNotificationVariant.alta:
        return colorScheme.error;
      case SfNotificationVariant.media:
        return semantic.warning;
      case SfNotificationVariant.baja:
        return semantic.info;
      case SfNotificationVariant.exito:
        return semantic.success;
    }
  }

  String get _defaultEyebrow {
    switch (variant) {
      case SfNotificationVariant.alta:
        return 'PRIORIDAD ALTA';
      case SfNotificationVariant.media:
        return 'PRIORIDAD MEDIA';
      case SfNotificationVariant.baja:
        return 'PRIORIDAD BAJA';
      case SfNotificationVariant.exito:
        return 'ÉXITO';
    }
  }

  String get _eyebrowText => eyebrow.isNotEmpty ? eyebrow : _defaultEyebrow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = _accentColor(context);

    return Semantics(
      label: _eyebrowText,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.shape.md),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        color: colorScheme.surface,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4.0,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(context.shape.md),
                    bottomLeft: Radius.circular(context.shape.md),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _eyebrowText,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (message.isNotEmpty) ...[
                        const SizedBox(height: 4.0),
                        Text(
                          message,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                      if (message.isNotEmpty) ...[
                        const SizedBox(height: 4.0),
                        GestureDetector(
                          onTap: onDetail,
                          child: Text(
                            detailLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18.0),
                onPressed: onClose,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
