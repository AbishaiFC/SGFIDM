// Ticket FL-F5-02 — Matriz de roles y permisos.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/usecases/permissions_policy.dart';

Role _role(RoleKind kind, {int accountsCount = 0}) => Role(
      code: 'ROL-TEST',
      name: 'Rol de prueba',
      kind: kind,
      description: 'fixture',
      permissions: const <PermissionKey>[],
      scope: const RoleScope(
        branches: ScopeBranches.active,
        sales: SalesScope.own,
        showCosts: false,
        customizeWidgets: false,
        showDestructive: false,
        configureNotifications: false,
      ),
      editable: true,
      deletable: true,
      accountsCount: accountsCount,
      createdAt: '2026-12-07T09:00:00.000Z',
    );

void main() {
  const policy = PermissionsPolicy();

  group('PermissionsPolicy', () {
    test('propietario no editable ni eliminable, sí asignable', () {
      final owner = _role(RoleKind.owner, accountsCount: 1);
      expect(policy.canEdit(owner), isFalse);
      expect(policy.canDelete(owner), isFalse);
      expect(policy.canAssignAccounts(owner), isTrue);
    });

    test('predefinido editable y asignable, no eliminable', () {
      final predefined = _role(RoleKind.predefined);
      expect(policy.canEdit(predefined), isTrue);
      expect(policy.canDelete(predefined), isFalse);
      expect(policy.canAssignAccounts(predefined), isTrue);

      final withAccounts = _role(RoleKind.predefined, accountsCount: 3);
      expect(policy.canEdit(withAccounts), isTrue);
      expect(policy.canDelete(withAccounts), isFalse);
      expect(policy.canAssignAccounts(withAccounts), isTrue);
    });

    test('personalizado sin cuentas eliminable, sin asignación', () {
      final custom = _role(RoleKind.custom);
      expect(policy.canEdit(custom), isTrue);
      expect(policy.canDelete(custom), isTrue);
      expect(policy.canAssignAccounts(custom), isFalse);
    });

    test('personalizado con cuentas no eliminable', () {
      final custom = _role(RoleKind.custom, accountsCount: 2);
      expect(policy.canEdit(custom), isTrue);
      expect(policy.canDelete(custom), isFalse);
      expect(policy.canAssignAccounts(custom), isFalse);
    });
  });
}
