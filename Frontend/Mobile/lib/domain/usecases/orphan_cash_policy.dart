// Ticket FL-F5-04 — Caja huérfana R1-R7.

import 'package:sgfidm_mobile/domain/entities/operations.dart';

enum OrphanCashLevel { none, warning2h, warning24h, warning48h }

/// Acciones que AUTH-14 ofrece ante una caja huérfana.
enum OrphanCashAction { continuar, cerrarPorTercero, reportar }

class OrphanCashPolicy {
  const OrphanCashPolicy();

  /// Niveles de alerta por tiempo transcurrido (horas).
  OrphanCashLevel levelForHours(int hours) {
    if (hours >= 48) return OrphanCashLevel.warning48h;
    if (hours >= 24) return OrphanCashLevel.warning24h;
    if (hours >= 2) return OrphanCashLevel.warning2h;
    return OrphanCashLevel.none;
  }

  /// Nivel según la edad exacta de la sesión abierta.
  OrphanCashLevel levelForAge(Duration age) {
    if (age.isNegative) return OrphanCashLevel.none;
    return levelForHours(age.inHours);
  }

  /// Nivel para una sesión de caja: solo las abiertas envejecen; una caja
  /// cerrada (o inexistente) nunca es huérfana.
  OrphanCashLevel levelForSession(CashSession? session, DateTime now) {
    if (session == null || session.status != CashSessionStatus.abierta) {
      return OrphanCashLevel.none;
    }
    final openedAt = DateTime.tryParse(session.openedAt);
    if (openedAt == null) return OrphanCashLevel.none;
    return levelForAge(now.difference(openedAt));
  }

  /// Texto de aviso para cada nivel (sin aviso en [OrphanCashLevel.none]).
  String? messageForLevel(OrphanCashLevel level) {
    switch (level) {
      case OrphanCashLevel.none:
        return null;
      case OrphanCashLevel.warning2h:
        return 'Tu caja lleva abierta más de 2 horas. Revísala al cierre.';
      case OrphanCashLevel.warning24h:
        return 'Tu caja lleva abierta más de 24 horas. Ciérrala o repórtala.';
      case OrphanCashLevel.warning48h:
        return 'Tu caja lleva abierta más de 48 horas. '
            'Requiere atención inmediata.';
    }
  }

  /// Nunca se cierra automáticamente.
  bool shouldAutoClose() => false;

  /// Acciones disponibles en AUTH-14: continuar, cerrar por tercero, reportar.
  List<OrphanCashAction> availableActions() =>
      const <OrphanCashAction>[
        OrphanCashAction.continuar,
        OrphanCashAction.cerrarPorTercero,
        OrphanCashAction.reportar,
      ];
}
