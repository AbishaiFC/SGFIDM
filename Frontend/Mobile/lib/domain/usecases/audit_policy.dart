// Ticket FL-F5-08 — Auditoría de eventos sensibles.

enum AuditEventType { priceChange, adjustment, permissionChange, other }

/// Catálogo cerrado de auditoría (Specs §13.3, T21, B13).
///
/// La política decide qué se registra; la capa de datos persiste.
/// Solo se auditan operaciones sensibles: las ventas normales no se auditan.
class AuditPolicy {
  const AuditPolicy();

  /// Eventos sensibles que requieren previous/next value (B13):
  /// únicamente precio, ajuste de inventario y cambio de permisos.
  static const Set<AuditEventType> sensitiveEvents = {
    AuditEventType.priceChange,
    AuditEventType.adjustment,
    AuditEventType.permissionChange,
  };

  /// Verifica si un evento es sensible (y por tanto auditable).
  bool isSensitive(AuditEventType type) => sensitiveEvents.contains(type);

  /// Solo los eventos sensibles llevan Valor Anterior / Valor Nuevo.
  bool recordsValueDiff(AuditEventType type) => isSensitive(type);

  /// Diff persistible del evento: incluye previous/next únicamente en
  /// eventos sensibles; en el resto devuelve `null` (sin esas columnas).
  Map<String, Object?>? valueDiffFor(
    AuditEventType type, {
    required Object? previousValue,
    required Object? nextValue,
  }) {
    if (!recordsValueDiff(type)) return null;
    return <String, Object?>{
      'previousValue': previousValue,
      'nextValue': nextValue,
    };
  }

  /// Retención en meses: la auditoría se conserva 12 meses.
  int retentionMonths() => 12;

  /// Fecha de corte de la retención: eventos anteriores a 12 meses
  /// desde [now] ya no se conservan.
  DateTime retentionCutoff(DateTime now) => DateTime(
        now.year,
        now.month - retentionMonths(),
        now.day,
        now.hour,
        now.minute,
        now.second,
      );

  /// Un evento creado en el corte o después sigue dentro de retención.
  bool isWithinRetention(DateTime createdAt, DateTime now) =>
      !createdAt.isBefore(retentionCutoff(now));

  /// Un evento fuera de retención ya expiró y puede purgarse.
  bool isExpired(DateTime createdAt, DateTime now) =>
      !isWithinRetention(createdAt, now);
}
