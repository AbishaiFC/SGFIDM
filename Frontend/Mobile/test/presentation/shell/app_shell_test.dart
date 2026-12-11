// Ticket FL-F3-02 — Shell con NavigationDrawer y topbar (Android).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/notifications_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart' as domain;
import 'package:sgfidm_mobile/presentation/pages/reports/reports_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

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
