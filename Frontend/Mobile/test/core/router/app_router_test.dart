// Ticket FL-F3-01 — Router go_router del MVP Solo.
// Refs: Docs/01-Specs/Inventario_Vistas_Figma_vs_Specs_v2.3.md §4; PWA: app.routes.ts + feature routes; Android: back gesture y deep links.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/notifications_repository.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/login_page.dart';
import 'package:sgfidm_mobile/presentation/pages/dashboard/dashboard_page.dart';
import 'package:sgfidm_mobile/presentation/pages/home/welcome_config_page.dart';
import 'package:sgfidm_mobile/presentation/pages/products/products_page.dart';
import 'package:sgfidm_mobile/presentation/pages/reports/reports_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

Widget _host(GoRouter router) => ProviderScope(
      overrides: [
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
