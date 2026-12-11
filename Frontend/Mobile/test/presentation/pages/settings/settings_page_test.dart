// Ticket FL-F4-15 — CONF-01 Configuración (hub).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/home/welcome_config_page.dart';
import 'package:sgfidm_mobile/presentation/pages/settings/settings_page.dart';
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

class _FakeBusiness extends HttpBusinessRepository {
  _FakeBusiness() : super(apiClient: ApiClient());

  @override
  Future<Business> getBusiness() async => const Business(
        code: 'BIZ-001',
        name: 'Mi Negocio',
        currency: 'MXN',
        currencyLocked: false,
        flags: BusinessModeFlags(
          sucursalesMultiples: false,
          empleadosRegistrados: false,
        ),
        state: BusinessState.operational,
        implicitBranchCode: 'SUC-001',
        createdAt: '2026-12-07T09:00:00.000Z',
      );
}

Widget _wiredApp() => ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth()),
        shellBusinessProvider.overrideWithValue(_FakeBusiness()),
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
        routerConfig:
            createAppRouter(initialLocation: '/dashboard/settings'),
      ),
    );

void main() {
  testWidgets('SettingsPage renderiza items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SettingsPage(
          items: [
            SettingsItem(title: 'Negocio', icon: Icons.business),
            SettingsItem(title: 'Seguridad', icon: Icons.security),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Negocio'), findsOneWidget);
    expect(find.text('Seguridad'), findsOneWidget);
  });

  testWidgets('SettingsPage tap en item', (WidgetTester tester) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsPage(
          items: const [SettingsItem(title: 'Negocio', icon: Icons.business)],
          onItemTap: (i) => tapped = i,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Negocio'));
    await tester.pumpAndSettle();

    expect(tapped, 0);
  });

  group('cableado del hub', () {
    testWidgets('muestra opciones reales desde la configuración',
        (tester) async {
      await tester.pumpWidget(_wiredApp());
      await tester.pumpAndSettle();

      expect(find.text('Negocio'), findsOneWidget);
      expect(find.text('Mi Negocio · MXN'), findsOneWidget);
      expect(find.text('Métodos de pago'), findsOneWidget);
      expect(find.text('Seguridad'), findsOneWidget);
      expect(find.text('Auditoría'), findsOneWidget);
      expect(find.text('Comprobantes'), findsOneWidget);
      expect(find.text('Sucursal'), findsOneWidget);
      expect(find.text('SUC-001'), findsOneWidget);
      // Sin accesos a funciones fuera del MVP (CONF-06/08/09, empleados).
      expect(find.text('Empleados'), findsNothing);
      expect(find.text('Administrar sucursales'), findsNothing);
    });

    testWidgets('Negocio navega a la pantalla existente de configuración',
        (tester) async {
      await tester.pumpWidget(_wiredApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Negocio'));
      await tester.pumpAndSettle();

      expect(find.byType(WelcomeConfigPage), findsOneWidget);
    });

    testWidgets('opción fuera del MVP muestra indicación clara',
        (tester) async {
      await tester.pumpWidget(_wiredApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Seguridad'));
      await tester.pumpAndSettle();

      expect(
        find.text('Esta opción no está disponible en el MVP Solo.'),
        findsOneWidget,
      );
      expect(find.byType(SettingsPage), findsOneWidget);
    });

    testWidgets('sucursal única remite a CONF-02 sin duplicar pantalla',
        (tester) async {
      await tester.pumpWidget(_wiredApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sucursal'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'En el MVP Solo se usa una sucursal única; su administración '
          'pertenece a CONF-02.',
        ),
        findsOneWidget,
      );
    });
  });
}
