// Ticket FL-F4-02 — INICIO-01 Bienvenida y configuración.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/presentation/pages/home/first_steps_page.dart';
import 'package:sgfidm_mobile/presentation/pages/home/welcome_config_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

class _FakeBusiness implements BusinessRepository {
  bool fail = false;
  Map<String, dynamic>? changes;
  bool implicitRequested = false;

  static const Business _business = Business(
    code: 'BIZ-001',
    name: 'Mi Negocio',
    currency: 'MXN',
    currencyLocked: false,
    flags: BusinessModeFlags(
      sucursalesMultiples: false,
      empleadosRegistrados: false,
    ),
    state: BusinessState.pendingConfig,
    implicitBranchCode: 'SUC-001',
    createdAt: '2026-12-11T00:00:00.000Z',
  );

  static const Branch _implicit = Branch(
    code: 'SUC-001',
    isImplicit: true,
    disabledPaymentMethods: <String>[],
    priceOverrides: <String, num>{},
    activo: true,
    createdAt: '2026-12-11T00:00:00.000Z',
  );

  @override
  Future<Business> updateBusiness(Map<String, dynamic> changes) async {
    this.changes = changes;
    if (fail) throw Exception('fallo al guardar');
    return _business;
  }

  @override
  Future<Branch> getImplicitBranch() async {
    implicitRequested = true;
    return _implicit;
  }

  @override
  Future<Business> getBusiness() => throw UnimplementedError();

  @override
  Future<Business> updateModeFlags(BusinessModeFlags flags) =>
      throw UnimplementedError();

  @override
  Future<List<Branch>> listBranches({bool activeOnly = false}) =>
      throw UnimplementedError();

  @override
  Future<Branch?> getBranch(BranchCode code) => throw UnimplementedError();

  @override
  Future<Branch> createBranch({
    required String name,
    String? address,
    String? phone,
  }) =>
      throw UnimplementedError();

  @override
  Future<Branch> updateBranch(BranchCode code, Map<String, dynamic> changes) =>
      throw UnimplementedError();

  @override
  Future<Branch> archiveBranch(BranchCode code) => throw UnimplementedError();

  @override
  Future<List<PaymentMethod>> listPaymentMethods({bool activeOnly = false}) =>
      throw UnimplementedError();

  @override
  Future<PaymentMethod> updatePaymentMethod(
    String code, {
    bool? globalEnabled,
    bool? activo,
    String? name,
  }) =>
      throw UnimplementedError();

  @override
  Future<BusinessSettings> getSettings() => throw UnimplementedError();

  @override
  Future<ReceiptConfig> getReceiptConfig() => throw UnimplementedError();

  @override
  Future<ReceiptConfig> updateReceiptConfig(ReceiptConfig receipt) =>
      throw UnimplementedError();

  @override
  Future<BusinessSettings> updateSettings(Map<String, dynamic> changes) =>
      throw UnimplementedError();
}

Widget _wiredApp(BusinessRepository business) => ProviderScope(
      overrides: [
        shellBusinessProvider.overrideWithValue(business),
        // FL-F7-03: la ruta destino lee firstStepsProvider; sin esta
        // sobreescritura el fake de negocio (getBusiness sin implementar)
        // dejaba la pantalla en estado de error tras navegar.
        firstStepsProvider.overrideWith(
          (ref) async => (
            steps: firstStepTitles,
            done: const <bool>[false, false, false, false],
          ),
        ),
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
        routerConfig: createAppRouter(initialLocation: '/home/configure'),
      ),
    );

void main() {
  testWidgets('WelcomeConfigPage renderiza campos y botón', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WelcomeConfigPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido a SGFIDM'), findsOneWidget);
    expect(find.text('Guardar y continuar'), findsOneWidget);
  });

  testWidgets('WelcomeConfigPage llama onSave', (WidgetTester tester) async {
    String? savedName;
    String? savedCurrency;
    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeConfigPage(
          onSave: (name, currency) async {
            savedName = name;
            savedCurrency = currency;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Mi Negocio');
    await tester.tap(find.text('Guardar y continuar'));
    await tester.pumpAndSettle();

    expect(savedName, 'Mi Negocio');
    expect(savedCurrency, 'MXN');
  });

  testWidgets('muestra error visible si onSave falla', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeConfigPage(
          onSave: (name, currency) async => throw Exception('fallo'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Mi Negocio');
    await tester.tap(find.text('Guardar y continuar'));
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudo guardar la configuración. Inténtalo de nuevo.'),
      findsOneWidget,
    );
  });

  group('cableado con BusinessRepository', () {
    testWidgets('guarda nombre/moneda, asegura SUC-001 y navega', (tester) async {
      final business = _FakeBusiness();
      await tester.pumpWidget(_wiredApp(business));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Mi Negocio');
      await tester.tap(find.text('Guardar y continuar'));
      await tester.pumpAndSettle();

      expect(business.changes, {'name': 'Mi Negocio', 'currency': 'MXN'});
      expect(business.implicitRequested, isTrue);
      expect(find.byType(FirstStepsPage), findsOneWidget);
    });

    testWidgets('si el repositorio falla no navega y muestra error',
        (tester) async {
      final business = _FakeBusiness()..fail = true;
      await tester.pumpWidget(_wiredApp(business));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Mi Negocio');
      await tester.tap(find.text('Guardar y continuar'));
      await tester.pumpAndSettle();

      expect(find.byType(WelcomeConfigPage), findsOneWidget);
      expect(
        find.text('No se pudo guardar la configuración. Inténtalo de nuevo.'),
        findsOneWidget,
      );
    });

    testWidgets('nombre vacío no guarda ni navega', (tester) async {
      final business = _FakeBusiness();
      await tester.pumpWidget(_wiredApp(business));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar y continuar'));
      await tester.pumpAndSettle();

      expect(business.changes, isNull);
      expect(find.byType(WelcomeConfigPage), findsOneWidget);
    });
  });
}
