// Ticket FL-F4-13 — FIN-08 Registrar gasto.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/data/repositories/finance_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/pages/finance/register_expense_page.dart';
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

class _FakeFinance extends HttpFinanceRepository {
  _FakeFinance() : super(apiClient: ApiClient());

  bool fail = false;
  int calls = 0;
  String? branch;
  String? concept;
  num? amount;
  String? methodCode;
  String? categoryCode;
  String? cashSessionCode;
  String? createdBy;

  @override
  Future<List<FinanceCategory>> listCategories({
    FinanceCategoryKind? kind,
    bool activeOnly = false,
  }) async =>
      const <FinanceCategory>[
        FinanceCategory(
          code: 'CAT-OFI',
          name: 'Oficina',
          kind: FinanceCategoryKind.gasto,
          implicit: false,
          active: true,
        ),
        FinanceCategory(
          code: 'VENTAS',
          name: 'Ventas',
          kind: FinanceCategoryKind.ingreso,
          implicit: true,
          active: true,
        ),
      ];

  @override
  Future<Expense> createExpense({
    required String branchCode,
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    String? cashSessionCode,
    String? createdBy,
  }) async {
    calls++;
    branch = branchCode;
    this.concept = concept;
    this.amount = amount;
    methodCode = paymentMethodCode;
    this.categoryCode = categoryCode;
    this.cashSessionCode = cashSessionCode;
    this.createdBy = createdBy;
    if (fail) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error del servidor',
      );
    }
    return Expense(
      code: 'GAS-001',
      branchCode: branchCode,
      concept: concept,
      amount: amount,
      paymentMethodCode: paymentMethodCode,
      categoryCode: categoryCode,
      cashSessionCode: cashSessionCode,
      linkedToCash: cashSessionCode != null,
      createdAt: '2026-12-11T10:00:00.000Z',
      createdBy: createdBy,
    );
  }
}

class _FakeBusiness extends HttpBusinessRepository {
  _FakeBusiness() : super(apiClient: ApiClient());

  @override
  Future<List<PaymentMethod>> listPaymentMethods(
          {bool activeOnly = false}) async =>
      const <PaymentMethod>[
        PaymentMethod(
          code: 'EFE',
          name: 'Efectivo',
          isCash: true,
          affectsCash: true,
          globalEnabled: true,
          activo: true,
          createdAt: '2026-12-07T09:00:00.000Z',
        ),
        PaymentMethod(
          code: 'TAR',
          name: 'Tarjeta',
          isCash: false,
          affectsCash: false,
          globalEnabled: true,
          activo: true,
          createdAt: '2026-12-07T09:00:00.000Z',
        ),
      ];
}

class _FakeCash extends HttpCashRepository {
  _FakeCash(this.hasOpen) : super(apiClient: ApiClient());

  final bool hasOpen;

  @override
  Future<CashSession?> getOpenSession(String employeeCode) async {
    if (!hasOpen) return null;
    return const CashSession(
      code: 'CAJ-001',
      employeeCode: 'EMP-003',
      branchCode: 'SUC-001',
      openedAt: '2026-12-11T08:00:00.000Z',
      initialFund: 500,
      status: CashSessionStatus.abierta,
      createdAt: '2026-12-11T08:00:00.000Z',
    );
  }
}

Widget _wiredApp(_FakeFinance finance, {required bool hasOpenCash}) =>
    ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth()),
        shellBusinessProvider.overrideWithValue(_FakeBusiness()),
        financeRepositoryProvider.overrideWithValue(finance),
        cashRepositoryProvider.overrideWithValue(_FakeCash(hasOpenCash)),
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
            createAppRouter(initialLocation: '/finance/gastos/registrar'),
      ),
    );

void main() {
  testWidgets('RegisterExpensePage renderiza campos y botón',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegisterExpensePage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Registrar gasto'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
  });

  testWidgets('RegisterExpensePage llama onSave con categoría y método',
      (WidgetTester tester) async {
    String? concept;
    String? amount;
    String? category;
    String? method;
    await tester.pumpWidget(
      MaterialApp(
        home: RegisterExpensePage(
          categories: const <String>['Oficina'],
          paymentMethods: const <String>['Efectivo'],
          onSave: (c, a, cat, m) async {
            concept = c;
            amount = a;
            category = cat;
            method = m;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Papelería');
    await tester.enterText(find.byType(TextField).at(1), '100');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(concept, 'Papelería');
    expect(amount, '100');
    expect(category, 'Oficina');
    expect(method, 'Efectivo');
  });

  group('cableado con FinanceViewModel', () {
    testWidgets('sin caja guarda el gasto como no vinculado', (tester) async {
      final finance = _FakeFinance();
      await tester.pumpWidget(_wiredApp(finance, hasOpenCash: false));
      await tester.pumpAndSettle();

      // La categoría de ingreso (Ventas) no aparece como opción de gasto.
      expect(find.text('Ventas'), findsNothing);
      expect(find.text('Oficina'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Papelería');
      await tester.enterText(find.byType(TextField).at(1), '100');
      await tester.tap(find.text('Guardar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(finance.calls, 1);
      expect(finance.branch, 'SUC-001');
      expect(finance.concept, 'Papelería');
      expect(finance.amount, 100);
      expect(finance.methodCode, 'EFE');
      expect(finance.categoryCode, 'CAT-OFI');
      expect(finance.cashSessionCode, isNull);
      expect(finance.createdBy, 'EMP-003');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.byType(RegisterExpensePage), findsNothing);
    });

    testWidgets('con caja abierta el gasto se vincula a la sesión',
        (tester) async {
      final finance = _FakeFinance();
      await tester.pumpWidget(_wiredApp(finance, hasOpenCash: true));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Papelería');
      await tester.enterText(find.byType(TextField).at(1), '100');
      await tester.tap(find.text('Guardar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(finance.calls, 1);
      expect(finance.cashSessionCode, 'CAJ-001');
    });

    testWidgets('monto inválido no llama al repositorio', (tester) async {
      final finance = _FakeFinance();
      await tester.pumpWidget(_wiredApp(finance, hasOpenCash: false));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Papelería');
      await tester.enterText(find.byType(TextField).at(1), '0');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(finance.calls, 0);
      expect(
        find.text('Ingresa un monto válido mayor a cero.'),
        findsOneWidget,
      );
    });

    testWidgets('concepto vacío es rechazado', (tester) async {
      final finance = _FakeFinance();
      await tester.pumpWidget(_wiredApp(finance, hasOpenCash: false));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(finance.calls, 0);
      expect(find.text('Ingresa el concepto o proveedor.'), findsOneWidget);
    });

    testWidgets('error del repositorio se muestra en la página',
        (tester) async {
      final finance = _FakeFinance()..fail = true;
      await tester.pumpWidget(_wiredApp(finance, hasOpenCash: false));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Papelería');
      await tester.enterText(find.byType(TextField).at(1), '100');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(finance.calls, 1);
      expect(find.text('Error del servidor'), findsOneWidget);
      expect(find.byType(RegisterExpensePage), findsOneWidget);
    });
  });
}
