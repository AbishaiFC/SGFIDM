// Ticket FL-F5-09 — Permiso de exportación y límite.

/// Permiso `report.export`, límite máximo de 50,000 filas y retención de
/// metadatos de 90 días (Specs §12.2). Los archivos exportados no se
/// conservan de forma permanente: solo viven sus metadatos 90 días.
class ExportPolicy {
  const ExportPolicy();

  /// Permiso requerido para exportar.
  String requiredPermission() => 'report.export';

  /// True si [permissions] incluye el permiso requerido.
  bool hasRequiredPermission(Set<String> permissions) =>
      permissions.contains(requiredPermission());

  /// Límite máximo de filas por exportación.
  int maxRows() => 50000;

  /// Verifica si la exportación excede el límite.
  bool exceedsLimit(int rows) => rows > maxRows();

  /// True si [rows] está dentro del límite (50,000 exactas sí cabe).
  bool isWithinLimit(int rows) => !exceedsLimit(rows);

  /// Retención de metadatos en días.
  int metadataRetentionDays() => 90;

  /// Fecha de corte de la retención de metadatos.
  DateTime metadataCutoff(DateTime now) =>
      now.subtract(Duration(days: metadataRetentionDays()));

  /// Un metadato creado en el corte o después sigue retenido.
  bool isMetadataRetained(DateTime exportedAt, DateTime now) =>
      !exportedAt.isBefore(metadataCutoff(now));

  /// Los archivos exportados no se guardan de forma permanente.
  bool keepsExportedFilesPermanently() => false;
}
