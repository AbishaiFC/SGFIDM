// Ticket FL-F4-04 — INICIO-03 Dashboard operativo.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart' as domain;
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/dashboard/dashboard_page.dart';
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
  domain.DateRangeKey? lastRange;

  @override
  Future<List<domain.DashboardIndicator>> getIndicators({
    domain.DateRangeKey range = domain.DateRangeKey.hoy,
  }) async {
    lastRange = range;
    return const <domain.DashboardIndicator>[
      domain.DashboardIndicator(
        eyebrow: 'Ventas del día',
        value: r'$250',
        delta: '',
        range: domain.DateRangeKey.hoy,
      ),
    ];
  }

  @override
  Future<List<domain.DashboardAlert>> getAlerts() async =>
      const <domain.DashboardAlert>[
        domain.DashboardAlert(
          title: 'Stock bajo',
          detail: 'Coca-Cola',
          route: '/inventory',
          action: 'Ver inventario',
          priority: domain.NotificationPriority.media,
        ),
      ];

  @override
  Future<List<domain.WidgetDefinition>> listWidgetDefinitions() async =>
      const <domain.WidgetDefinition>[];
  @override
  Future<List<domain.WidgetDefinition>> getWidgetsByPreset(domain.BusinessPreset preset) =>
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

Widget _wiredApp(Future<DashboardViewModel> Function(Ref) create) =>
    ProviderScope(
      overrides: [
        dashboardDataProvider.overrideWith(create),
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
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/dashboard'),
      ),
    );

void main() {
  testWidgets('DashboardPage renderiza indicadores', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardPage(
          indicators: [
            DashboardIndicator(label: 'Ventas', value: '10'),
            DashboardIndicator(label: 'Ingresos', value: '\$100'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VENTAS'), findsOneWidget);
    expect(find.text('INGRESOS'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('\$100'), findsOneWidget);
  });

  testWidgets('DashboardPage muestra estado vacío', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(isEmpty: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin datos'), findsOneWidget);
  });

  testWidgets('DashboardPage muestra alertas y actividad', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardPage(
          alerts: ['Stock bajo'],
          activities: ['Venta #1'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stock bajo'), findsOneWidget);
    expect(find.text('Venta #1'), findsOneWidget);
  });

  group('cableado con DashboardViewModel', () {
    testWidgets('carga indicadores y alertas del repositorio', (tester) async {
      final repo = _FakeDashboard();
      await tester.pumpWidget(
        _wiredApp((ref) async {
          final vm = DashboardViewModel(repo, SessionViewModel(_FakeAuth()));
          await vm.load(range: ref.watch(dashboardRangeProvider));
          return vm;
        }),
      );
      await tester.pumpAndSettle();

      expect(find.text('VENTAS DEL DÍA'), findsOneWidget);
      expect(find.text(r'$250'), findsOneWidget);
      expect(find.text('Stock bajo — Coca-Cola'), findsOneWidget);
      expect(repo.lastRange, domain.DateRangeKey.hoy);
    });

    testWidgets('cambiar el periodo recarga con el nuevo rango', (tester) async {
      final repo = _FakeDashboard();
      await tester.pumpWidget(
        _wiredApp((ref) async {
          final vm = DashboardViewModel(repo, SessionViewModel(_FakeAuth()));
          await vm.load(range: ref.watch(dashboardRangeProvider));
          return vm;
        }),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Semana'));
      await tester.pumpAndSettle();

      expect(repo.lastRange, domain.DateRangeKey.semana);
      expect(find.text('VENTAS DEL DÍA'), findsOneWidget);
    });

    testWidgets('error del repositorio muestra reintento visible', (tester) async {
      final failing = Completer<DashboardViewModel>();
      await tester.pumpWidget(_wiredApp((ref) => failing.future));
      failing.completeError(StateError('sin conexión'));
      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar los datos.'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });
}
