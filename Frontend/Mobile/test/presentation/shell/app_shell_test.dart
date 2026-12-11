// Ticket FL-F3-02 — Shell con NavigationDrawer y topbar (Android).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/data/repositories/notifications_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart' as domain;
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/reports/reports_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class _FakeAuth implements AuthRepository {

  @override
  Future<void> verifyEmail({required String token}) async {}

  @override
  Future<void> resendVerification(String email) async {}
  @override
  Future<LoginResult> login({required String email, required String password}) =>
      throw UnimplementedError();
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
  Future<void> logout() => throw UnimplementedError();
  @override
  Future<AuthUser?> getCurrentUser() async => null;
  @override
  Future<Session?> getCurrentSession() async => null;
  @override
  Future<bool> isAuthenticated() async => false;
}

class _FakeDashboard implements DashboardRepository {
  @override
  Future<List<domain.DashboardIndicator>> getIndicators({
    domain.DateRangeKey range = domain.DateRangeKey.hoy,
  }) async =>
      const <domain.DashboardIndicator>[
        domain.DashboardIndicator(
          eyebrow: 'Ventas blanco',
          value: '0',
          delta: '',
          range: domain.DateRangeKey.hoy,
        ),
      ];
  @override
  Future<List<domain.DashboardAlert>> getAlerts() async =>
      const <domain.DashboardAlert>[];
  @override
  Future<List<domain.WidgetDefinition>> listWidgetDefinitions() async =>
      const <domain.WidgetDefinition>[];
  @override
  Future<List<domain.WidgetDefinition>> getWidgetsByPreset(
          domain.BusinessPreset preset) =>
      throw UnimplementedError();
  @override
  Future<domain.WidgetPreference?> getPreferences(String accountCode) =>
      throw UnimplementedError();
  @override
  Future<domain.WidgetPreference> initPreferencesFromPreset({
    required String accountCode,
    required domain.BusinessPreset preset,
  }) =>
      throw UnimplementedError();
  @override
  Future<domain.WidgetPreference> reorderWidgets({
    required String accountCode,
    required List<domain.WidgetKey> order,
  }) =>
      throw UnimplementedError();
  @override
  Future<domain.WidgetPreference> hideWidget({
    required String accountCode,
    required domain.WidgetKey widgetKey,
  }) =>
      throw UnimplementedError();
  @override
  Future<domain.WidgetPreference> restoreWidget({
    required String accountCode,
    required domain.WidgetKey widgetKey,
  }) =>
      throw UnimplementedError();
  @override
  Future<domain.WidgetPreference> deleteWidget({
    required String accountCode,
    required domain.WidgetKey widgetKey,
  }) =>
      throw UnimplementedError();
  @override
  Future<domain.WidgetPreference> resetToPreset({
    required String accountCode,
    required domain.BusinessPreset preset,
  }) =>
      throw UnimplementedError();
}

Future<DashboardViewModel> _fakeDashboard(Ref ref) async {
  final vm = DashboardViewModel(_FakeDashboard(), SessionViewModel(_FakeAuth()));
  await vm.load(range: ref.watch(dashboardRangeProvider));
  return vm;
}

ShellContext _context({
  String rol = 'Administrador',
  String mode = 'solo',
  int unread = 3,
}) =>
    ShellContext(
      nameNegocio: 'Café de Prueba',
      nameUser: 'Ana López',
      rol: rol,
      mode: mode,
      unreadCount: unread,
    );

class _FakeNotifications implements NotificationsRepository {
  @override
  Future<List<domain.Notification>> listNotifications({
    required List<String> assignedBranchCodes,
    domain.NotificationState? state,
    domain.NotificationPriority? priority,
    bool activeOnly = false,
  }) =>
      Future.value(<domain.Notification>[]);

  @override
  Future<int> unreadCount({required List<String> assignedBranchCodes}) =>
      Future.value(0);

  @override
  Future<domain.Notification?> getNotification(domain.NotificationCode code) =>
      Future.value(null);

  @override
  Future<domain.Notification> markAsRead(domain.NotificationCode code) =>
      throw UnimplementedError();

  @override
  Future<domain.Notification> discard(domain.NotificationCode code) =>
      throw UnimplementedError();

  @override
  Future<List<domain.Notification>> markAllAsRead({
    required List<String> assignedBranchCodes,
  }) =>
      Future.value(<domain.Notification>[]);

  @override
  Future<domain.NotificationPreferences> getPreferences() =>
      throw UnimplementedError();

  @override
  Future<domain.NotificationPreferences> updatePreferences({
    required domain.NotificationPreferences preferences,
    required bool isOwner,
  }) =>
      throw UnimplementedError();

  @override
  Future<domain.Notification?> findAggregate({
    required String aggregateKey,
    int aggregationHours = 24,
  }) =>
      Future.value(null);
}

Widget _app(Widget child, ShellContext context,
    {GoRouter? router, Future<ShellContext>? contextFuture}) {
  return ProviderScope(
    overrides: [
      shellContextProvider.overrideWith(
        (ref) => contextFuture ?? Future.value(context),
      ),
      shellNotificationsProvider.overrideWith((ref) => _FakeNotifications()),
      dashboardDataProvider.overrideWith(_fakeDashboard),
    ],
    child: router == null
        ? MaterialApp(home: child)
        : MaterialApp.router(routerConfig: router),
  );
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra negocio, usuario, rol y badge desde repositorios',
      (tester) async {
    await tester.pumpWidget(
      _app(const AppShell(child: Text('Contenido')), _context()),
    );
    await _openDrawer(tester);

    expect(find.text('Contenido'), findsOneWidget);
    expect(find.text('Café de Prueba'), findsOneWidget);
    expect(find.text('Ana López'), findsOneWidget);
    expect(find.text('Administrador'), findsOneWidget);
    expect(find.text('3'), findsWidgets);
    expect(find.text('Mi negocio'), findsNothing);
  });

  testWidgets('el menú se gobierna por rol y modo Solo', (tester) async {
    await tester.pumpWidget(
      _app(
        const AppShell(child: Text('Contenido')),
        _context(rol: 'Almacenista'),
      ),
    );
    await _openDrawer(tester);

    expect(find.text('Productos'), findsOneWidget);
    expect(find.text('POS'), findsNothing);
    expect(find.text('Reportes'), findsNothing);
    expect(find.text('Configuración'), findsNothing);
  });

  testWidgets('el rol Propietario del mock tiene permisos de administrador',
      (tester) async {
    await tester.pumpWidget(
      _app(
        const AppShell(child: Text('Contenido')),
        _context(rol: 'Propietario'),
      ),
    );
    await _openDrawer(tester);

    expect(find.text('Reportes'), findsOneWidget);
    expect(find.text('Configuración'), findsOneWidget);
  });

  testWidgets('navega desde el drawer a una ruta real', (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(_app(const SizedBox.shrink(), _context(), router: router));
    router.go('/dashboard');
    await tester.pumpAndSettle();

    await _openDrawer(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Reportes'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportsPage), findsOneWidget);
  });

  testWidgets('el back gesture cierra el drawer antes de salir', (tester) async {
    await tester.pumpWidget(
      _app(const AppShell(child: Text('Contenido')), _context()),
    );
    await _openDrawer(tester);

    expect(
      find.byWidgetPredicate((w) => w is PopScope && !w.canPop),
      findsWidgets,
    );
  });

  testWidgets('en carga no muestra menú hasta tener identidad', (tester) async {
    final pending = Completer<ShellContext>();
    await tester.pumpWidget(
      _app(
        const AppShell(child: Text('Contenido')),
        _context(),
        contextFuture: pending.future,
      ),
    );
    await tester.pump();
    await _openDrawer(tester);

    expect(find.text('Contenido'), findsOneWidget);
    expect(find.text('POS'), findsNothing);
    expect(find.text('Reportes'), findsNothing);
  });

  testWidgets('ante error de contexto no inventa un rol', (tester) async {
    final failing = Completer<ShellContext>();
    await tester.pumpWidget(
      _app(
        const AppShell(child: Text('Contenido')),
        _context(),
        contextFuture: failing.future,
      ),
    );
    failing.completeError(StateError('sin sesión'));
    await tester.pumpAndSettle();
    await _openDrawer(tester);

    expect(find.text('Contenido'), findsOneWidget);
    expect(find.text('POS'), findsNothing);
    expect(find.text('Productos'), findsNothing);
  });

  testWidgets('la campana abre NOT-01 como ruta de pantalla completa',
      (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(_app(const SizedBox.shrink(), _context(), router: router));
    router.go('/dashboard');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pump();

    expect(router.state.uri.path, '/notifications');
  });
}
