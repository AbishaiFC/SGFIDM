// Ticket FL-F4-05 — INICIO-06 Actividad reciente.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart' as domain;
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart' as ops;
import 'package:sgfidm_mobile/presentation/pages/dashboard/activity_panel.dart';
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

Widget _wiredApp(Future<List<String>> activity) => ProviderScope(
      overrides: [
        recentActivityProvider.overrideWith((ref) => activity),
        dashboardDataProvider.overrideWith((ref) async {
          final vm =
              DashboardViewModel(_FakeDashboard(), SessionViewModel(_FakeAuth()));
          await vm.load();
          return vm;
        }),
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
        routerConfig: createAppRouter(initialLocation: '/dashboard/activity'),
      ),
    );

void main() {
  testWidgets('ActivityPanel muestra lista de actividades', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ActivityPanel(activities: ['Venta #1', 'Venta #2']),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Venta #1'), findsOneWidget);
    expect(find.text('Venta #2'), findsOneWidget);
  });

  testWidgets('ActivityPanel muestra estado vacío con CTA', (WidgetTester tester) async {
    var ctaCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ActivityPanel(onCta: () => ctaCalled = true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin actividad'), findsOneWidget);
    await tester.tap(find.text('Ir al dashboard'));
    await tester.pumpAndSettle();
    expect(ctaCalled, isTrue);
  });

  test('formatSaleActivity usa folio y total de la venta', () {
    const sale = ops.Sale(
      code: 'VTA-001',
      branchCode: 'SUC-001',
      cashierCode: 'EMP-003',
      lines: <ops.SaleLine>[],
      globalDiscount: 0,
      paymentMethodCode: 'EFE',
      total: 250,
      status: ops.SaleStatus.confirmada,
      createdAt: '2026-12-11T10:00:00.000Z',
    );
    expect(formatSaleActivity(sale), 'Venta VTA-001 — \$250');
  });

  group('cableado desde ventas confirmadas', () {
    testWidgets('muestra la actividad del repositorio', (tester) async {
      await tester.pumpWidget(
        _wiredApp(Future.value(const <String>['Venta VTA-002 — \$80'])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Venta VTA-002 — \$80'), findsOneWidget);
    });

    testWidgets('vacío muestra CTA que lleva al dashboard', (tester) async {
      await tester.pumpWidget(_wiredApp(Future.value(const <String>[])));
      await tester.pumpAndSettle();

      expect(find.text('Sin actividad'), findsOneWidget);
      await tester.tap(find.text('Ir al dashboard'));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardPage), findsOneWidget);
    });

    testWidgets('error muestra reintento visible', (tester) async {
      final failing = Completer<List<String>>();
      await tester.pumpWidget(_wiredApp(failing.future));
      failing.completeError(StateError('sin conexión'));
      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar los datos.'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });
}
