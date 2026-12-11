// Ticket FL-F4-01 — AUTH-01 Login del propietario.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/login_page.dart';
import 'package:sgfidm_mobile/presentation/pages/home/welcome_config_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

const Session _session = Session(
  id: 'SES-TEST',
  accountCode: 'EMP-003',
  roleCode: 'ROL-OWNER',
  activeBranchCode: 'SUC-001',
  startedAt: '2026-12-11T00:00:00.000Z',
  expiresAt: '2026-12-12T00:00:00.000Z',
  lastActivityAt: '2026-12-11T00:00:00.000Z',
  status: SessionStatus.active,
);

const Role _ownerRole = Role(
  code: 'ROL-OWNER',
  name: 'Propietario',
  kind: RoleKind.owner,
  description: 'Propietario del negocio',
  permissions: <PermissionKey>[PermissionKeys.posOperate],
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

class _FakeAuth implements AuthRepository {

  @override
  Future<void> verifyEmail({required String token}) async {}

  @override
  Future<void> resendVerification(String email) async {}
  bool fail = false;
  String? email;
  String? password;
  Session? session;

  @override
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    this.email = email;
    this.password = password;
    if (fail) throw Exception('credenciales rechazadas');
    session = _session;
    return const LoginResult(
      session: _session,
      account: Account(
        code: 'EMP-003',
        status: AccountStatus.active,
        failedAttempts: 0,
        pinFailedAttempts: 0,
      ),
      employee: Employee(
        code: 'EMP-003',
        fullName: 'Ana',
        phone: '',
        branchCodes: <String>['SUC-001'],
        status: EmployeeStatus.active,
        accountCode: 'EMP-003',
        activo: true,
        createdAt: '2026-12-07T09:00:00.000Z',
      ),
      role: _ownerRole,
      requiresBranchSelection: false,
      businessState: 'ready',
    );
  }

  @override
  Future<LoginResult> loginEmployee({
    required String code,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> verifyOtp({required String code, required String otp}) =>
      throw UnimplementedError();

  @override
  Future<Account> createAccount({
    required String name,
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> recoveryAccount(String email) => throw UnimplementedError();

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async => session = null;

  @override
  Future<AuthUser?> getCurrentUser() => throw UnimplementedError();

  @override
  Future<Session?> getCurrentSession() async => session;

  @override
  Future<bool> isAuthenticated() async => session != null;
}

Widget _wiredApp(AuthRepository auth) => ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(auth),
        shellContextProvider.overrideWith(
          (ref) => Future.value(
            const ShellContext(
              nameNegocio: '',
              nameUser: '',
              rol: 'Administrador',
              mode: 'solo',
              unreadCount: 0,
            ),
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: createAppRouter()),
    );

void main() {
  testWidgets('LoginPage renderiza campos y botón', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('SGFIDM'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Registrarse'), findsOneWidget);
    expect(find.text('Recuperar contraseña'), findsOneWidget);
    expect(find.text('Soy Empleado'), findsNothing);
  });

  testWidgets('LoginPage muestra error genérico al fallar', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          onLogin: (email, password) async {
            throw Exception('fail');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'test@test.com');
    await tester.enterText(find.byType(TextField).last, 'password');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Credenciales inválidas'), findsOneWidget);
  });

  group('cableado con AuthRepository', () {
    testWidgets('credenciales válidas abren sesión y navegan', (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_wiredApp(auth));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).first,
        'ana@minegocio.mx',
      );
      await tester.enterText(find.byType(TextField).last, 'Password1!');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      expect(find.byType(WelcomeConfigPage), findsOneWidget);
      expect(auth.email, 'ana@minegocio.mx');
      expect(auth.password, 'Password1!');
      expect(await auth.getCurrentSession(), isNotNull);
    });

    testWidgets('credenciales rechazadas muestran error y no navegan',
        (tester) async {
      final auth = _FakeAuth()..fail = true;
      await tester.pumpWidget(_wiredApp(auth));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).first,
        'ana@minegocio.mx',
      );
      await tester.enterText(find.byType(TextField).last, 'incorrecta');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('Credenciales inválidas'), findsOneWidget);
      expect(await auth.getCurrentSession(), isNull);
    });
  });
}
