// Ticket FL-F3-01 — Router go_router del MVP Solo.
// Refs: Docs/01-Specs/Inventario_Vistas_Figma_vs_Specs_v2.3.md §4; PWA: app.routes.ts + feature routes; Android: back gesture y deep links.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/data/repositories/notifications_repository.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/data/repositories/reports_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart' as catalog;
import 'package:sgfidm_mobile/domain/entities/engagement.dart' as domain;
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/login_page.dart';
import 'package:sgfidm_mobile/presentation/pages/dashboard/dashboard_page.dart';
import 'package:sgfidm_mobile/presentation/pages/home/welcome_config_page.dart';
import 'package:sgfidm_mobile/presentation/pages/products/products_page.dart';
import 'package:sgfidm_mobile/presentation/pages/reports/reports_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/products_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/reports_viewmodel.dart';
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
  Future<List<domain.DashboardAlert>> getAlerts() async => const <domain.DashboardAlert>[];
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

class _FakeProducts implements ProductsRepository {
  @override
  Future<List<catalog.Product>> listProducts({bool activeOnly = false}) async =>
      const <catalog.Product>[];
  @override
  Future<catalog.Product?> getProduct(catalog.ProductCode code) =>
      throw UnimplementedError();
  @override
  Future<catalog.Product?> getProductByBarcode(String barcode) =>
      throw UnimplementedError();
  @override
  Future<catalog.Product> createProduct({
    required String name,
    required num salePrice,
    required int stock,
    String? barcode,
    catalog.CategoryCode? categoryCode,
    String? description,
    String? unitOfMeasure,
    String? imageUrl,
    num? acquisitionCost,
    int? minimumStock,
  }) =>
      throw UnimplementedError();
  @override
  Future<catalog.Product> updateProduct(
          catalog.ProductCode code, Map<String, dynamic> changes) =>
      throw UnimplementedError();
  @override
  Future<catalog.Product> archiveProduct(catalog.ProductCode code) =>
      throw UnimplementedError();
  @override
  Future<List<catalog.ProductCategory>> listCategories(
          {bool activeOnly = false}) =>
      throw UnimplementedError();
  @override
  Future<catalog.ProductCategory?> getCategory(catalog.CategoryCode code) =>
      throw UnimplementedError();
  @override
  Future<catalog.ProductCategory> createCategory({
    required String name,
    String? description,
  }) =>
      throw UnimplementedError();
  @override
  Future<catalog.ProductCategory> updateCategory(
    catalog.CategoryCode code,
    Map<String, dynamic> changes,
  ) =>
      throw UnimplementedError();
  @override
  Future<catalog.ProductCategory> archiveCategory(catalog.CategoryCode code) =>
      throw UnimplementedError();
}

class _FakeReports implements ReportsRepository {
  @override
  Future<List<domain.ReportDefinition>> listReportDefinitions() async =>
      const <domain.ReportDefinition>[];

  @override
  Future<domain.ReportDefinition?> getReportDefinition(
          domain.ReportKey code) =>
      throw UnimplementedError();

  @override
  Future<List<domain.ExportRecord>> listExports({
    domain.ReportKey? reportCode,
    bool activeOnly = false,
  }) =>
      throw UnimplementedError();

  @override
  Future<domain.ExportRecord?> getExport(domain.ExportCode code) =>
      throw UnimplementedError();

  @override
  Future<domain.ExportRecord> requestExport({
    required domain.ExportRequest request,
    required bool hasExportPermission,
    String? requestedBy,
  }) =>
      throw UnimplementedError();

  @override
  Future<domain.ExportRecord> discardExport(domain.ExportCode code) =>
      throw UnimplementedError();

  @override
  domain.ReportContextHeader buildContextHeader({
    required String period,
    required List<String> branches,
    required String userCode,
    required String currency,
    List<domain.ReportFilterEntry> filters =
        const <domain.ReportFilterEntry>[],
  }) =>
      domain.ReportContextHeader(
        period: period,
        branches: branches,
        filters: filters,
        generatedAt: '',
        userCode: userCode,
        currency: currency,
      );
}

class _FakeBusiness extends HttpBusinessRepository {
  _FakeBusiness() : super(apiClient: ApiClient());

  @override
  Future<catalog.Business> getBusiness() async => const catalog.Business(
        code: 'BIZ-001',
        name: 'Negocio',
        currency: 'MXN',
        currencyLocked: false,
        flags: catalog.BusinessModeFlags(
          sucursalesMultiples: false,
          empleadosRegistrados: false,
        ),
        state: catalog.BusinessState.operational,
        implicitBranchCode: 'SUC-001',
        createdAt: '2026-12-07T09:00:00.000Z',
      );
}

Future<DashboardViewModel> _fakeDashboard(Ref ref) async {
  final vm = DashboardViewModel(_FakeDashboard(), SessionViewModel(_FakeAuth()));
  await vm.load(range: ref.watch(dashboardRangeProvider));
  return vm;
}

Widget _host(GoRouter router) => ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth()),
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
        shellNotificationsProvider.overrideWith(
          (ref) => HttpNotificationsRepository(apiClient: ApiClient()),
        ),
        dashboardDataProvider.overrideWith(_fakeDashboard),
        productsViewModelProvider.overrideWithValue(
          ProductsViewModel(_FakeProducts(), SessionViewModel(_FakeAuth())),
        ),
        shellBusinessProvider.overrideWithValue(_FakeBusiness()),
        reportsViewModelProvider.overrideWithValue(
          ReportsViewModel(_FakeReports(), SessionViewModel(_FakeAuth())),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );

void main() {
  test('el MVP Solo declara 15 rutas', () {
    expect(mvpPaths, hasLength(15));
    expect(mvpPaths, contains(loginPath));
    expect(mvpPaths, contains('/home/configure'));
    expect(mvpPaths, contains('/dashboard'));
  });

  testWidgets('la ruta inicial renderiza la LoginPage real', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(_host(router));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Login Admin'), findsNothing);
  });

  testWidgets('navegación por código a dashboard usa el shell y la vista real',
      (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(_host(router));
    await tester.pumpAndSettle();

    router.go('/dashboard');
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('deep link a /products abre la vista real', (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(_host(router));
    await tester.pumpAndSettle();

    router.go('/products');
    await tester.pumpAndSettle();

    expect(find.byType(ProductsPage), findsOneWidget);
  });

  testWidgets('guard de modo Solo redirige rutas no disponibles', (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(_host(router));
    await tester.pumpAndSettle();

    router.go('/employees');
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeConfigPage), findsOneWidget);
  });

  test('las 15 rutas MVP están declaradas como GoRoute', () {
    final declared = <String>{};
    void walk(RouteBase route) {
      if (route is GoRoute) declared.add(route.path);
      for (final child in route.routes) {
        walk(child);
      }
    }

    createAppRouter().configuration.routes.forEach(walk);
    for (final path in mvpPaths) {
      expect(declared, contains(path), reason: 'ruta declarada: $path');
    }
  });

  testWidgets('deep link de entrada a /reports abre la vista real', (tester) async {
    final router = createAppRouter(initialLocation: '/reports');
    await tester.pumpWidget(_host(router));
    await tester.pumpAndSettle();

    expect(find.byType(ReportsPage), findsOneWidget);
  });

  testWidgets('una ruta desconocida redirige al login', (tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(_host(router));
    await tester.pumpAndSettle();

    router.go('/no-existe');
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });
}
