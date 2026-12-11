// Ticket FL-F5-02 — Matriz de roles y permisos.

import 'package:sgfidm_mobile/domain/entities/identity.dart';

/// Matriz de roles (Specs §5): el propietario no es editable ni eliminable;
/// los predefinidos son editables en permisos pero no eliminables; los
/// personalizados son editables y eliminables solo si no tienen cuentas,
/// y no se les asignan cuentas.
class PermissionsPolicy {
  const PermissionsPolicy();

  /// El propietario no se edita.
  bool canEdit(Role role) => role.kind != RoleKind.owner;

  /// Solo el personalizado sin cuentas es eliminable.
  bool canDelete(Role role) =>
      role.kind == RoleKind.custom && role.accountsCount == 0;

  /// Los personalizados no pueden tener cuentas asignadas.
  bool canAssignAccounts(Role role) => role.kind != RoleKind.custom;
}
