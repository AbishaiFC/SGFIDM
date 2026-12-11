// Ticket FL-F3-03 — Guards de modo Solo.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/core/router/solo_guard.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/notifications_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/inventory/inventory_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

class _FakeAuth extends HttpAuthRepository {
  _FakeAuth() : super(apiClient: ApiClient());

  @override
  Future<AuthUser?> getCurrentUser() async => const AuthUser(
        code: 'EMP-003',
        name: 'Ana',
        rol: 'Propietario',
        branches: <String>['SUC-001'],
        cuentaBloqueada: false,
        intentosFallidos: 0,
      );

  @override
  Future<Session?> getCurrentSession() async => const Session(
        id: 'SES-TEST',
        accountCode: 'EMP-003',
        roleCode: 'ROL-OWNER',
        activeBranchCode: 'SUC-001',
        terminalCode: 'POS-001',
        startedAt: '2026-12-11T00:00:00.000Z',
        expiresAt: '2026-12-12T00:00:00.000Z',
        lastActivityAt: '2026-12-11T00:00:00.000Z',
        status: SessionStatus.active,
      );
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
        inventoryItemsProvider.overrideWith(
          (ref) => Future.value(const <InventoryItem>[]),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );

void main() {
  group('soloGuard', () {
    test('en modo Solo redirige select-branch a /home', () {
      expect(soloGuard('/dashboard/select-branch', isSoloMode: true), '/home');
    });

    test('en modo Solo redirige módulos no disponibles', () {
      expect(soloGuard('/employees', isSoloMode: true), '/home');
      expect(soloGuard('/branches', isSoloMode: true), '/home');
    });

    test('en modo Solo permite /inventory (ruta del MVP)', () {
      expect(soloGuard('/inventory', isSoloMode: true), isNull);
    });

    test('en modo extendido no redirige ninguna de las tres', () {
      expect(soloGuard('/dashboard/select-branch', isSoloMode: false), isNull);
      expect(soloGuard('/employees', isSoloMode: false), isNull);
      expect(soloGuard('/branches', isSoloMode: false), isNull);
    });

    test('permite rutas disponibles del MVP', () {
      expect(soloGuard('/home', isSoloMode: true), isNull);
      expect(soloGuard('/pos', isSoloMode: true), isNull);
      expect(soloGuard('/cash', isSoloMode: true), isNull);
      expect(soloGuard('/products', isSoloMode: true), isNull);
      expect(soloGuard('/finance', isSoloMode: true), isNull);
      expect(soloGuard('/reports', isSoloMode: true), isNull);
      expect(soloGuard('/notifications', isSoloMode: true), isNull);
    });
  });

  testWidgets('navegación real a /inventory en modo Solo muestra INV-01',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(_host(router));
    await tester.pumpAndSettle();

    router.go('/inventory');
    await tester.pumpAndSettle();

    expect(find.byType(InventoryPage), findsOneWidget);
    expect(router.state.uri.path, '/inventory');
  });
}
