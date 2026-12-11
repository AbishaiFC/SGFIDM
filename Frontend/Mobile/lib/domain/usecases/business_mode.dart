// Ticket FL-F5-01 — Flags de modo del negocio.

import 'package:sgfidm_mobile/domain/entities/catalog.dart' as catalog;

/// Modo del negocio.
enum BusinessMode { solo, multi }

/// Flags de modo del negocio.
class BusinessModeFlags {
  const BusinessModeFlags({
    required this.multipleBranches,
    required this.hasEmployees,
  });

  final bool multipleBranches;
  final bool hasEmployees;

  /// Puente desde los flags persistidos en `Business.flags`
  /// (`sucursalesMultiples` / `empleadosRegistrados`).
  factory BusinessModeFlags.fromCatalog(catalog.BusinessModeFlags flags) {
    return BusinessModeFlags(
      multipleBranches: flags.sucursalesMultiples,
      hasEmployees: flags.empleadosRegistrados,
    );
  }

  /// Puente hacia los flags persistidos en `Business.flags`.
  catalog.BusinessModeFlags toCatalog() {
    return catalog.BusinessModeFlags(
      sucursalesMultiples: multipleBranches,
      empleadosRegistrados: hasEmployees,
    );
  }

  /// Determina el modo actual.
  BusinessMode get mode {
    if (multipleBranches || hasEmployees) {
      return BusinessMode.multi;
    }
    return BusinessMode.solo;
  }

  /// Evalúa si debe cambiar a multi por nueva sucursal.
  static BusinessModeFlags onBranchCreated(BusinessModeFlags current, int totalBranches) {
    return BusinessModeFlags(
      multipleBranches: current.multipleBranches || totalBranches >= 2,
      hasEmployees: current.hasEmployees,
    );
  }

  /// Evalúa si debe cambiar a multi por nuevo empleado.
  static BusinessModeFlags onEmployeeCreated(BusinessModeFlags current) {
    return BusinessModeFlags(
      multipleBranches: current.multipleBranches,
      hasEmployees: true,
    );
  }

  /// Archivar no revierte el modo (solo acumula).
  static BusinessModeFlags onArchive(BusinessModeFlags current) {
    return current;
  }
}
