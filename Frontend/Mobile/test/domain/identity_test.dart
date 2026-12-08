// Ticket FL-F1-02 — modelos de identidad, roles y permisos.
// Datos tomados de la fuente única assets/data/seed.json (FL-F1-01).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';

Map<String, dynamic> _seed() => json.decode(
      File('assets/data/seed.json').readAsStringSync(),
    ) as Map<String, dynamic>;

Map<String, dynamic> _first(Map<String, dynamic> seed, String resource) =>
    (seed[resource] as List<dynamic>).first as Map<String, dynamic>;

void main() {
  test('PermissionKeys cubre las 36 claves canónicas', () {
    expect(PermissionKeys.all.length, 36);
    expect(PermissionKeys.all.toSet().length, 36);
    expect(
      PermissionKeys.all,
      containsAll(<String>[PermissionKeys.reportExport, PermissionKeys.auditView, PermissionKeys.configManage]),
    );
  });

  test('Permission y Role se hidratan desde seed.json', () {
    final Map<String, dynamic> seed = _seed();

    final List<Permission> permissions = (seed['permissions'] as List<dynamic>)
        .map((dynamic p) => Permission.fromJson((p as Map).cast<String, dynamic>()))
        .toList();
    expect(permissions.length, 36);
    expect(permissions.first.key, PermissionKeys.posOperate);
    expect(permissions.first.sensitive, isFalse);

    final List<Role> roles = (seed['roles'] as List<dynamic>)
        .map((dynamic r) => Role.fromJson((r as Map).cast<String, dynamic>()))
        .toList();
    expect(roles.length, 4);

    final Role owner = roles.firstWhere((Role r) => r.kind == RoleKind.owner);
    expect(owner.editable, isFalse);
    expect(owner.deletable, isFalse);
    expect(owner.scope.branches, ScopeBranches.all);
    expect(owner.scope.sales, SalesScope.consolidated);

    final Role cashier = roles.firstWhere((Role r) => r.code == 'ROL-CAJERO');
    expect(cashier.scope.sales, SalesScope.own);
    expect(cashier.scope.showCosts, isFalse);
    expect(cashier.permissions, contains(PermissionKeys.salesViewOwn));
  });

  test('Empleado, Cuenta y Sesión son entidades separadas', () {
    final Map<String, dynamic> seed = _seed();

    final Employee employee = Employee.fromJson(_first(seed, 'employees'));
    expect(employee.code, 'EMP-003');
    expect(employee.hasAccount, isTrue);
    expect(employee.branchCodes.length, 3);

    final Account account = Account.fromJson(_first(seed, 'accounts'));
    expect(account.status, AccountStatus.active);
    expect(account.isBlocked, isFalse);

    final Session session = Session.fromJson(_first(seed, 'sessions'));
    expect(session.isActive, isTrue);
    expect(session.activeBranchCode, 'SUC-001');
    expect(session.lastActivityAt, session.startedAt);

    final Employee sinCuenta = Employee.fromJson(<String, dynamic>{
      ..._first(seed, 'employees'),
      'code': 'EMP-099',
      'accountCode': null,
      'roleCode': null,
    });
    expect(sinCuenta.hasAccount, isFalse);
    expect(sinCuenta.roleCode, isNull);
  });

  test('Cuenta bloqueada y sesión revocada se modelan', () {
    final Map<String, dynamic> seed = _seed();

    final Account blocked = Account.fromJson(<String, dynamic>{
      ..._first(seed, 'accounts'),
      'status': 'blocked',
      'failedAttempts': 5,
    });
    expect(blocked.isBlocked, isTrue);
    expect(blocked.failedAttempts, 5);

    final Session revoked = Session.fromJson(<String, dynamic>{
      ..._first(seed, 'sessions'),
      'status': 'revoked',
      'revokedAt': '2026-12-07T10:00:00.000Z',
      'revocationReason': 'Segundo inicio de sesión',
    });
    expect(revoked.isActive, isFalse);
    expect(revoked.revocationReason, 'Segundo inicio de sesión');
  });

  test('Terminal no recuerda dispositivo y token OTP se serializa', () {
    final Map<String, dynamic> seed = _seed();
    final Terminal terminal = Terminal.fromJson(_first(seed, 'terminals'));
    expect(terminal.rememberDevice, isFalse);

    const AccessToken token = AccessToken(
      token: '123456',
      purpose: TokenPurpose.otp,
      expiresAt: '2026-12-07T09:05:00.000Z',
    );
    expect(token.toJson()['purpose'], 'otp');
    expect(AccessToken.fromJson(token.toJson()).purpose, TokenPurpose.otp);
  });

  test('LoginResult compone el contexto completo y hace round-trip', () {
    final Map<String, dynamic> seed = _seed();
    final Map<String, dynamic> json = <String, dynamic>{
      'session': _first(seed, 'sessions'),
      'account': _first(seed, 'accounts'),
      'employee': _first(seed, 'employees'),
      'role': _first(seed, 'roles'),
      'requiresBranchSelection': true,
      'pendingCashCode': 'CAJ-002',
      'businessState': 'operational',
    };

    final LoginResult result = LoginResult.fromJson(json);
    expect(result.requiresBranchSelection, isTrue);
    expect(result.pendingCashCode, 'CAJ-002');
    expect(result.role.kind, RoleKind.owner);
    expect(LoginResult.fromJson(result.toJson()).employee.code, 'EMP-003');
  });
}
