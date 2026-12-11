// Ticket FL-F5-03 — Estado vacío T39 por sin sucursal.

/// Política de acceso por sucursal.
class BranchAccessPolicy {
  const BranchAccessPolicy();

  /// Módulos que requieren sucursal.
  static const Set<String> branchRequiredModules = {'pos', 'cash', 'inventory'};

  /// Verifica si un módulo está bloqueado por falta de sucursal.
  bool isBlocked(String module, bool hasBranch) {
    if (!branchRequiredModules.contains(module)) return false;
    return !hasBranch;
  }

  /// Leyenda estándar y bloqueante T39 (§14/B12), con resolución indicada.
  static const String noBranchMessage =
      'Sin sucursal asignada. Contacta al Administrador para que configure '
      'tu acceso operativo';

  /// Mensaje de estado vacío estándar para cualquier módulo restringido.
  String emptyMessage(String module) => noBranchMessage;
}
