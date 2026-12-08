// Ticket FL-F1-12 — Repositorio de finanzas.
// Refs: Docs/01-Specs/Specs_v2.3.md §10.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/finance_repository.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';

// ---------------------------------------------------------------------------
// Semilla mínima
// ---------------------------------------------------------------------------

const String _ts = '2026-12-09T10:00:00.000Z';

Map<String, dynamic> _buildSeed({
  List<Map<String, dynamic>>? incomes,
  List<Map<String, dynamic>>? expenses,
  List<Map<String, dynamic>>? financeCategories,
  List<Map<String, dynamic>>? sales,
  List<Map<String, dynamic>>? cashSessions,
  List<Map<String, dynamic>>? cashMovements,
}) => <String, dynamic>{
  'incomes': incomes ?? <Map<String, dynamic>>[],
  'expenses': expenses ?? <Map<String, dynamic>>[],
  'finance-categories': financeCategories ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'VENTAS',
          'name': 'Ventas',
          'kind': 'ingreso',
          'implicit': true,
          'active': true,
        },
        <String, dynamic>{
          'code': 'CATF-001',
          'name': 'Insumos',
          'kind': 'gasto',
          'implicit': false,
          'active': true,
        },
      ],
  'sales': sales ?? <Map<String, dynamic>>[],
  'cash-sessions': cashSessions ?? <Map<String, dynamic>>[],
  'cash-movements': cashMovements ?? <Map<String, dynamic>>[],
};

Map<String, dynamic> _income({
  String code = 'ING-001',
  String branch = 'SUC-001',
  String? annulledAt,
}) => <String, dynamic>{
  'code': code,
  'branchCode': branch,
  'concept': 'Ingreso extraordinario',
  'amount': 1000,
  'paymentMethodCode': 'MP-001',
  'exceptional': true,
  'annulledAt': annulledAt,
  'createdAt': _ts,
};

Map<String, dynamic> _expense({
  String code = 'GAS-001',
  String branch = 'SUC-001',
  bool linkedToCash = false,
  String? cashSessionCode,
  String? annulledAt,
  num amount = 500,
}) => <String, dynamic>{
  'code': code,
  'branchCode': branch,
  'concept': 'Bolsas y empaque',
  'amount': amount,
  'paymentMethodCode': 'MP-001',
  'categoryCode': 'CATF-001',
  'cashSessionCode': cashSessionCode,
  'linkedToCash': linkedToCash,
  'annulledAt': annulledAt,
  'createdAt': _ts,
};

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HttpFinanceRepository — contrato', () {
    test('implementa FinanceRepository', () {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
      expect(repo, isA<FinanceRepository>());
    });
  });

  // -------------------------------------------------------------------------
  // Ingresos
  // -------------------------------------------------------------------------

  group('Ingresos — lectura', () {
    late FinanceRepository repo;

    setUp(() {
      repo = HttpFinanceRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            incomes: <Map<String, dynamic>>[
              _income(code: 'ING-001'),
              _income(code: 'ING-002', branch: 'SUC-002'),
              _income(code: 'ING-003', annulledAt: _ts),
            ],
          ),
        ),
      );
    });

    test('listIncomes devuelve todos los ingresos', () async {
      final List<Income> all = await repo.listIncomes();
      expect(all, hasLength(3));
    });

    test('listIncomes filtra por sucursal', () async {
      final List<Income> suc1 =
          await repo.listIncomes(branchCode: 'SUC-001');
      expect(suc1, hasLength(2));
    });

    test('listIncomes(activeOnly: true) excluye anulados', () async {
      final List<Income> active =
          await repo.listIncomes(activeOnly: true);
      expect(active, hasLength(2));
      expect(active.every((Income i) => i.annulledAt == null), isTrue);
    });

    test('getIncome devuelve ingreso existente', () async {
      final Income? income = await repo.getIncome('ING-001');
      expect(income, isNotNull);
      expect(income!.amount, 1000);
    });

    test('getIncome devuelve null para código inexistente', () async {
      expect(await repo.getIncome('ING-999'), isNull);
    });
  });

  group('Ingresos — creación y anulación', () {
    late FinanceRepository repo;

    setUp(() {
      repo = HttpFinanceRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('createIncome persiste y devuelve el ingreso', () async {
      final Income created = await repo.createIncome(
        branchCode: 'SUC-001',
        concept: 'Alquiler de espacio',
        amount: 2500,
        paymentMethodCode: 'MP-001',
        exceptional: true,
      );
      expect(created.concept, 'Alquiler de espacio');
      expect(created.amount, 2500);
      expect(created.annulledAt, isNull);

      final Income? fetched = await repo.getIncome(created.code);
      expect(fetched, isNotNull);
    });

    test('annulIncome marca annulledAt y conserva el registro', () async {
      final Income created = await repo.createIncome(
        branchCode: 'SUC-001',
        concept: 'Test anulación',
        amount: 100,
        paymentMethodCode: 'MP-001',
      );

      final Income annulled = await repo.annulIncome(
        created.code,
        reason: 'Registrado por error',
      );

      expect(annulled.annulledAt, isNotNull);
      expect(annulled.annulmentReason, 'Registrado por error');

      // Inmutable: el registro sigue existiendo.
      final Income? fetched = await repo.getIncome(created.code);
      expect(fetched!.annulledAt, isNotNull);
    });

    test('annulIncome lanza alreadyAnnulled si ya fue anulado', () async {
      final FinanceRepository repoWithAnnulled = HttpFinanceRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            incomes: <Map<String, dynamic>>[
              _income(code: 'ING-ANN', annulledAt: _ts),
            ],
          ),
        ),
      );

      await expectLater(
        repoWithAnnulled.annulIncome(
          'ING-ANN',
          reason: 'Doble anulación',
        ),
        throwsA(
          isA<FinanceException>().having(
            (FinanceException e) => e.code,
            'code',
            FinanceErrorCode.alreadyAnnulled,
          ),
        ),
      );
    });

    test('annulIncome lanza notFound para ingreso inexistente', () async {
      await expectLater(
        repo.annulIncome('ING-999', reason: 'No existe'),
        throwsA(
          isA<FinanceException>().having(
            (FinanceException e) => e.code,
            'code',
            FinanceErrorCode.notFound,
          ),
        ),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Gastos — badge "No vinculado" (§10.2)
  // -------------------------------------------------------------------------

  group('Gastos — vinculación a caja', () {
    test(
      'createExpense sin cashSessionCode → linkedToCash: false (No vinculado)',
      () async {
        final FinanceRepository repo = HttpFinanceRepository(
          apiClient: ApiClient(seedLoader: () async => _buildSeed()),
        );

        final Expense expense = await repo.createExpense(
          branchCode: 'SUC-001',
          concept: 'Materiales de limpieza',
          amount: 300,
          paymentMethodCode: 'MP-001',
        );

        expect(expense.linkedToCash, isFalse);
        expect(expense.cashSessionCode, isNull);
      },
    );

    test(
      'createExpense con cashSessionCode → linkedToCash: true',
      () async {
        final FinanceRepository repo = HttpFinanceRepository(
          apiClient: ApiClient(seedLoader: () async => _buildSeed()),
        );

        final Expense expense = await repo.createExpense(
          branchCode: 'SUC-001',
          concept: 'Cambio de fondo',
          amount: 200,
          paymentMethodCode: 'MP-001',
          cashSessionCode: 'CAJ-001',
        );

        expect(expense.linkedToCash, isTrue);
        expect(expense.cashSessionCode, 'CAJ-001');
      },
    );

    test('listExpenses(unlinkedOnly: true) devuelve solo los no vinculados',
        () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            expenses: <Map<String, dynamic>>[
              _expense(code: 'GAS-001', linkedToCash: false),
              _expense(
                code: 'GAS-002',
                linkedToCash: true,
                cashSessionCode: 'CAJ-001',
              ),
              _expense(code: 'GAS-003', linkedToCash: false),
            ],
          ),
        ),
      );

      final List<Expense> unlinked =
          await repo.listExpenses(unlinkedOnly: true);
      expect(unlinked, hasLength(2));
      expect(unlinked.every((Expense e) => !e.linkedToCash), isTrue);
    });
  });

  group('Gastos — anulación', () {
    late FinanceRepository repo;

    setUp(() {
      repo = HttpFinanceRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('annulExpense marca annulledAt con motivo', () async {
      final Expense created = await repo.createExpense(
        branchCode: 'SUC-001',
        concept: 'Gasto de prueba',
        amount: 150,
        paymentMethodCode: 'MP-001',
      );

      final Expense annulled = await repo.annulExpense(
        created.code,
        reason: 'Duplicado accidental',
      );

      expect(annulled.annulledAt, isNotNull);
      expect(annulled.annulmentReason, 'Duplicado accidental');
    });

    test('annulExpense lanza alreadyAnnulled en gasto ya anulado', () async {
      final FinanceRepository repoWithAnnulled = HttpFinanceRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            expenses: <Map<String, dynamic>>[
              _expense(code: 'GAS-ANN', annulledAt: _ts),
            ],
          ),
        ),
      );

      await expectLater(
        repoWithAnnulled.annulExpense(
          'GAS-ANN',
          reason: 'Doble anulación',
        ),
        throwsA(
          isA<FinanceException>().having(
            (FinanceException e) => e.code,
            'code',
            FinanceErrorCode.alreadyAnnulled,
          ),
        ),
      );
    });

    test('listExpenses(activeOnly: true) excluye anulados', () async {
      final FinanceRepository repoWithMixed = HttpFinanceRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            expenses: <Map<String, dynamic>>[
              _expense(code: 'GAS-010'),
              _expense(code: 'GAS-011', annulledAt: _ts),
            ],
          ),
        ),
      );

      final List<Expense> active =
          await repoWithMixed.listExpenses(activeOnly: true);
      expect(active, hasLength(1));
    });
  });

  // -------------------------------------------------------------------------
  // Categorías financieras
  // -------------------------------------------------------------------------

  group('Categorías financieras', () {
    late FinanceRepository repo;

    setUp(() {
      repo = HttpFinanceRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listCategories devuelve todas', () async {
      final List<FinanceCategory> all = await repo.listCategories();
      expect(all, hasLength(2));
    });

    test('listCategories filtra por kind', () async {
      final List<FinanceCategory> gastos = await repo.listCategories(
        kind: FinanceCategoryKind.gasto,
      );
      expect(gastos, hasLength(1));
      expect(gastos.first.code, 'CATF-001');
    });

    test('createCategory crea y devuelve la categoría', () async {
      final FinanceCategory created = await repo.createCategory(
        name: 'Servicios',
        kind: FinanceCategoryKind.gasto,
      );
      expect(created.name, 'Servicios');
      expect(created.implicit, isFalse);
      expect(created.active, isTrue);
    });

    test('createCategory lanza implicitCategoryNotEditable para código VENTAS',
        () async {
      await expectLater(
        repo.createCategory(
          name: 'Ventas clon',
          kind: FinanceCategoryKind.ingreso,
          code: 'VENTAS',
        ),
        throwsA(
          isA<FinanceException>().having(
            (FinanceException e) => e.code,
            'code',
            FinanceErrorCode.implicitCategoryNotEditable,
          ),
        ),
      );
    });

    test('archiveCategory archiva categoría no implícita', () async {
      final FinanceCategory archived =
          await repo.archiveCategory('CATF-001');
      expect(archived.active, isFalse);
    });

    test('archiveCategory lanza implicitCategoryNotEditable en "VENTAS"',
        () async {
      await expectLater(
        repo.archiveCategory('VENTAS'),
        throwsA(
          isA<FinanceException>().having(
            (FinanceException e) => e.code,
            'code',
            FinanceErrorCode.implicitCategoryNotEditable,
          ),
        ),
      );
    });

    test('archiveCategory lanza notFound para categoría inexistente', () async {
      await expectLater(
        repo.archiveCategory('CATF-999'),
        throwsA(
          isA<FinanceException>().having(
            (FinanceException e) => e.code,
            'code',
            FinanceErrorCode.notFound,
          ),
        ),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Resumen financiero — ingreso comercial vs flujo de efectivo (§10.2)
  // -------------------------------------------------------------------------

  group('Resumen financiero — separación comercial / efectivo', () {
    Map<String, dynamic> _buildFinanceSeed() => _buildSeed(
      sales: <Map<String, dynamic>>[
        // Venta confirmada SUC-001: total 550, costo 90*2=180
        <String, dynamic>{
          'code': 'VTA-001',
          'branchCode': 'SUC-001',
          'cashierCode': 'EMP-001',
          'terminalCode': 'TER-001',
          'lines': <Map<String, dynamic>>[
            <String, dynamic>{
              'productCode': 'PROD-001',
              'quantity': 2,
              'unitPrice': 185,
              'unitCost': 90,
              'discount': 0,
              'subtotal': 370,
            },
            <String, dynamic>{
              'productCode': 'PROD-002',
              'quantity': 1,
              'unitPrice': 180,
              'unitCost': null, // sin costo → estimada
              'discount': 0,
              'subtotal': 180,
            },
          ],
          'globalDiscount': 0,
          'paymentMethodCode': 'MP-001',
          'total': 550,
          'status': 'confirmada',
          'confirmedAt': _ts,
          'createdAt': _ts,
        },
        // Venta cancelada → no cuenta como ingreso comercial
        <String, dynamic>{
          'code': 'VTA-002',
          'branchCode': 'SUC-001',
          'cashierCode': 'EMP-001',
          'terminalCode': 'TER-001',
          'lines': <Map<String, dynamic>>[],
          'globalDiscount': 0,
          'paymentMethodCode': 'MP-001',
          'total': 100,
          'status': 'cancelada',
          'createdAt': _ts,
        },
      ],
      expenses: <Map<String, dynamic>>[
        _expense(code: 'GAS-001', amount: 100, linkedToCash: false),
        _expense(
          code: 'GAS-002',
          amount: 50,
          linkedToCash: true,
          cashSessionCode: 'CAJ-001',
        ),
      ],
      cashSessions: <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'CAJ-001',
          'employeeCode': 'EMP-001',
          'branchCode': 'SUC-001',
          'openedAt': _ts,
          'initialFund': 500,
          'status': 'abierta',
          'createdAt': _ts,
        },
      ],
      cashMovements: <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'MOVC-001',
          'cashSessionCode': 'CAJ-001',
          'type': 'fondo-inicial',
          'amount': 500,
          'affectsPhysicalCash': true,
          'createdAt': _ts,
        },
        <String, dynamic>{
          'code': 'MOVC-002',
          'cashSessionCode': 'CAJ-001',
          'type': 'venta-efectivo',
          'amount': 370,
          'affectsPhysicalCash': true,
          'createdAt': _ts,
        },
        <String, dynamic>{
          'code': 'MOVC-003',
          'cashSessionCode': 'CAJ-001',
          'type': 'salida-manual',
          'amount': 50,
          'affectsPhysicalCash': true,
          'createdAt': _ts,
        },
      ],
    );

    test('commercialIncome es la suma de ventas confirmadas (no de caja)',
        () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient:
            ApiClient(seedLoader: () async => _buildFinanceSeed()),
      );

      final FinanceSummaryResult summary =
          await repo.getSummary(branchCode: 'SUC-001');

      // Solo VTA-001 está confirmada → 550
      expect(summary.commercialIncome, 550);
    });

    test('cashFlow se calcula desde caja, no desde ventas (§10.2)', () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient:
            ApiClient(seedLoader: () async => _buildFinanceSeed()),
      );

      final FinanceSummaryResult summary =
          await repo.getSummary(branchCode: 'SUC-001');

      // fondo 500 + venta-efectivo 370 − salida-manual 50 = 820
      expect(summary.cashFlow, 820);
    });

    test('grossProfit = commercialIncome − cogs', () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient:
            ApiClient(seedLoader: () async => _buildFinanceSeed()),
      );

      final FinanceSummaryResult summary =
          await repo.getSummary(branchCode: 'SUC-001');

      // cogs = 90*2 = 180 (PROD-002 sin costo no suma)
      expect(summary.cogs, 180);
      expect(summary.grossProfit, 370); // 550 − 180
    });

    test('grossProfitEstimated es true si algún producto no tiene costo',
        () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient:
            ApiClient(seedLoader: () async => _buildFinanceSeed()),
      );

      final FinanceSummaryResult summary =
          await repo.getSummary(branchCode: 'SUC-001');

      expect(summary.grossProfitEstimated, isTrue);
    });

    test('netProfit = grossProfit − operatingExpenses', () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient:
            ApiClient(seedLoader: () async => _buildFinanceSeed()),
      );

      final FinanceSummaryResult summary =
          await repo.getSummary(branchCode: 'SUC-001');

      // operatingExpenses = 100 + 50 = 150
      expect(summary.operatingExpenses, 150);
      expect(summary.netProfit, 220); // 370 − 150
    });

    test('unlinkedExpenses cuenta gastos sin caja vinculada', () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient:
            ApiClient(seedLoader: () async => _buildFinanceSeed()),
      );

      final FinanceSummaryResult summary =
          await repo.getSummary(branchCode: 'SUC-001');

      // GAS-001 linkedToCash: false
      expect(summary.unlinkedExpenses, 1);
    });

    test('getSummary de otra sucursal devuelve ceros', () async {
      final FinanceRepository repo = HttpFinanceRepository(
        apiClient:
            ApiClient(seedLoader: () async => _buildFinanceSeed()),
      );

      final FinanceSummaryResult summary =
          await repo.getSummary(branchCode: 'SUC-999');

      expect(summary.commercialIncome, 0);
      expect(summary.cashFlow, 0);
      expect(summary.grossProfit, 0);
      expect(summary.netProfit, 0);
    });
  });
}
