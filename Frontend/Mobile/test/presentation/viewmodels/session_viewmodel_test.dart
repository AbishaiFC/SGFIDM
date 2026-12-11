// Ticket FL-F1-17 — ViewModel de sesión, rol y permisos.
// Refs: Docs/01-Specs/Specs_v2.3.md §1.2, §1.8, §5;

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class MockAuthRepository implements AuthRepository {

  @override
  Future<void> verifyEmail({required String token}) async {}

  @override
  Future<void> resendVerification(String email) async {}
  MockAuthRepository({this.user, this.session});

  final AuthUser? user;
  final Session? session;

  @override
  Future<LoginResult> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> loginEmployee(
      {required String code, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> verifyOtp({required String code, required String otp}) =>
      throw UnimplementedError();

  @override
  Future<Account> createAccount(
      {required String name,
      required String email,
      required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> recoveryAccount(String email) => throw UnimplementedError();

  @override
  Future<void> resetPassword(
      {required String token, required String newPassword}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthUser?> getCurrentUser() async => user;

  @override
  Future<Session?> getCurrentSession() async => session;

  @override
  Future<bool> isAuthenticated() async =>
      session != null && session!.isActive;
}

Role _cashierRole() => const Role(
  code: 'ROL-CAJERO',
  name: 'Cajero',
  kind: RoleKind.predefined,
  description: 'Cajero de punto de venta',
  permissions: <PermissionKey>[
    PermissionKeys.posOperate,
    PermissionKeys.salesViewOwn,
  ],
  scope: RoleScope(
    branches: ScopeBranches.active,
    sales: SalesScope.own,
    showCosts: false,
    customizeWidgets: false,
    showDestructive: false,
    configureNotifications: false,
  ),
  editable: false,
  deletable: false,
  accountsCount: 0,
  createdAt: '2026-12-07T09:00:00.000Z',
);

Role _ownerRole() => const Role(
  code: 'ROL-OWNER',
  name: 'Propietario',
  kind: RoleKind.owner,
  description: 'Propietario del negocio',
  permissions: <PermissionKey>[
    PermissionKeys.posOperate,
    PermissionKeys.reportExport,
    PermissionKeys.costsView,
    PermissionKeys.rolesManage,
  ],
  scope: RoleScope(
    branches: ScopeBranches.all,
    sales: SalesScope.consolidated,
    showCosts: true,
    customizeWidgets: true,
    showDestructive: true,
    configureNotifications: true,
  ),
  editable: true,
  deletable: true,
  accountsCount: 1,
  createdAt: '2026-12-07T09:00:00.000Z',
);

Account _activeAccount() => const Account(
  code: 'EMP-001',
  status: AccountStatus.active,
  failedAttempts: 0,
  pinFailedAttempts: 0,
);

Account _blockedAccount() => const Account(
  code: 'EMP-002',
  status: AccountStatus.blocked,
  failedAttempts: 5,
  pinFailedAttempts: 5,
);

Session _activeSession(String roleCode) => Session(
  id: 'SES-001',
  accountCode: 'EMP-001',
  roleCode: roleCode,
  activeBranchCode: 'SUC-001',
  startedAt: '2026-12-08T09:00:00.000Z',
  expiresAt: '2026-12-08T18:00:00.000Z',
  lastActivityAt: '2026-12-08T09:00:00.000Z',
  status: SessionStatus.active,
);

AuthUser _singleBranchUser() => const AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-CAJERO',
  branches: <String>['SUC-001'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

AuthUser _multiBranchUser() => const AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-OWNER',
  branches: <String>['SUC-001', 'SUC-002', 'SUC-003'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

AuthUser _noBranchUser() => const AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-CAJERO',
  branches: <String>[],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

void main() {
  group('SessionViewModel — reglas de sesión y rol', () {
    test('isAuthenticated true con sesión activa', () async {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      await vm.load();
      expect(vm.isAuthenticated, isTrue);
    });

    test('isAuthenticated false sin sesión', () async {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: null,
      ));
      await vm.load();
      expect(vm.isAuthenticated, isFalse);
    });

    test('activeBranch devuelve sucursal de la sesión', () async {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      await vm.load();
      expect(vm.activeBranch, 'SUC-001');
    });

    test('shouldBlockOperations true cuando cuenta bloqueada', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _blockedAccount());
      expect(vm.shouldBlockOperations, isTrue);
    });

    test('shouldBlockOperations false cuando cuenta activa', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _activeAccount());
      expect(vm.shouldBlockOperations, isFalse);
    });

    test('usesImplicitBranch true con una sola sucursal', () async {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      await vm.load();
      expect(vm.usesImplicitBranch, isTrue);
    });

    test('usesImplicitBranch false con múltiples sucursales', () async {
      final vm = SessionViewModel(MockAuthRepository(
        user: _multiBranchUser(),
        session: _activeSession('ROL-OWNER'),
      ));
      await vm.load();
      expect(vm.usesImplicitBranch, isFalse);
    });

    test('usesImplicitBranch false sin sucursales', () async {
      final vm = SessionViewModel(MockAuthRepository(
        user: _noBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      await vm.load();
      expect(vm.usesImplicitBranch, isFalse);
    });

    test('salesFilter own para cajero', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _activeAccount());
      expect(vm.salesFilter, SalesScope.own);
    });

    test('salesFilter consolidated para propietario', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _multiBranchUser(),
        session: _activeSession('ROL-OWNER'),
      ));
      vm.setSessionData(role: _ownerRole(), account: _activeAccount());
      expect(vm.salesFilter, SalesScope.consolidated);
    });

    test('showCosts false para cajero', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _activeAccount());
      expect(vm.showCosts, isFalse);
    });

    test('showCosts true para propietario', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _multiBranchUser(),
        session: _activeSession('ROL-OWNER'),
      ));
      vm.setSessionData(role: _ownerRole(), account: _activeAccount());
      expect(vm.showCosts, isTrue);
    });

    test('canExport true si rol tiene report.export', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _multiBranchUser(),
        session: _activeSession('ROL-OWNER'),
      ));
      vm.setSessionData(role: _ownerRole(), account: _activeAccount());
      expect(vm.canExport, isTrue);
    });

    test('canExport false si rol no tiene report.export', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _activeAccount());
      expect(vm.canExport, isFalse);
    });

    test('canEditRole false para el propietario (matriz §5)', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _multiBranchUser(),
        session: _activeSession('ROL-OWNER'),
      ));
      vm.setSessionData(role: _ownerRole(), account: _activeAccount());
      expect(vm.canEditRole, isFalse);
    });

    test('canEditRole true para rol predefinido', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _activeAccount());
      expect(vm.canEditRole, isTrue);
    });

    test('canDeleteRole false para el propietario (matriz §5)', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _multiBranchUser(),
        session: _activeSession('ROL-OWNER'),
      ));
      vm.setSessionData(role: _ownerRole(), account: _activeAccount());
      expect(vm.canDeleteRole, isFalse);
    });

    test('canDeleteRole false para rol predefinido', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _activeAccount());
      expect(vm.canDeleteRole, isFalse);
    });

    test('sin sucursal bloquea módulos T39 y con sucursal permite', () async {
      final withBranch = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      await withBranch.load();
      expect(withBranch.hasBranch, isTrue);
      expect(withBranch.isModuleBlocked('inventory'), isFalse);

      const noBranchSession = Session(
        id: 'SES-000',
        accountCode: 'EMP-001',
        roleCode: 'ROL-CAJERO',
        activeBranchCode: '',
        terminalCode: 'POS-001',
        startedAt: '2026-12-08T09:00:00.000Z',
        expiresAt: '2026-12-08T18:00:00.000Z',
        lastActivityAt: '2026-12-08T09:00:00.000Z',
        status: SessionStatus.active,
      );
      final noBranch = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: noBranchSession,
      ));
      await noBranch.load();
      expect(noBranch.hasBranch, isFalse);
      expect(noBranch.isModuleBlocked('pos'), isTrue);
      expect(noBranch.isModuleBlocked('cash'), isTrue);
      expect(noBranch.isModuleBlocked('inventory'), isTrue);
      expect(noBranch.isModuleBlocked('products'), isFalse);
      expect(noBranch.noBranchMessage, contains('Sin sucursal asignada'));
    });

    test('can true cuando rol tiene el permiso', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _multiBranchUser(),
        session: _activeSession('ROL-OWNER'),
      ));
      vm.setSessionData(role: _ownerRole(), account: _activeAccount());
      expect(vm.can(PermissionKeys.posOperate), isTrue);
      expect(vm.can(PermissionKeys.costsView), isTrue);
    });

    test('can false cuando rol no tiene el permiso', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      vm.setSessionData(role: _cashierRole(), account: _activeAccount());
      expect(vm.can(PermissionKeys.reportExport), isFalse);
      expect(vm.can(PermissionKeys.rolesManage), isFalse);
    });

    test('can false sin rol asignado', () {
      final vm = SessionViewModel(MockAuthRepository(
        user: _singleBranchUser(),
        session: _activeSession('ROL-CAJERO'),
      ));
      expect(vm.can(PermissionKeys.posOperate), isFalse);
    });
  });
}
