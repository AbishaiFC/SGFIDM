// Ticket FL-F1-22 — ViewModel de finanzas.
// Refs: Docs/01-Specs/Specs_v2.3.md §10.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/finance_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/finance_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class MockAuthRepository implements AuthRepository {

  @override
  Future<void> verifyEmail({required String token}) async {}

  @override
  Future<void> resendVerification(String email) async {}
  MockAuthRepository({this.user, this.session});

  final AuthUser? user;
  final Session? session;

  @override
  Future<LoginResult> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> loginEmployee(
      {required String code, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> verifyOtp({required String code, required String otp}) =>
      throw UnimplementedError();

  @override
  Future<Account> createAccount(
      {required String name,
      required String email,
      required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> recoveryAccount(String email) => throw UnimplementedError();

  @override
  Future<void> resetPassword(
      {required String token, required String newPassword}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthUser?> getCurrentUser() async => user;

  @override
  Future<Session?> getCurrentSession() async => session;

  @override
  Future<bool> isAuthenticated() async =>
      session != null && session!.isActive;
}

class MockFinanceRepository implements FinanceRepository {
  MockFinanceRepository({
    this.incomes = const [],
    this.expenses = const [],
    this.categories = const [],
    this.summary,
    this.shouldThrow = false,
  });

  final List<Income> incomes;
  final List<Expense> expenses;
  final List<FinanceCategory> categories;
  final FinanceSummaryResult? summary;
  final bool shouldThrow;

  final List<Income> createdIncomes = <Income>[];
  final List<Expense> createdExpenses = <Expense>[];
  final List<IncomeCode> annulledIncomes = <IncomeCode>[];
  final List<ExpenseCode> annulledExpenses = <ExpenseCode>[];
  final List<String> createdCategories = <String>[];
  final List<String> archivedCategories = <String>[];

  @override
  Future<List<Income>> listIncomes({
    String? branchCode,
    bool activeOnly = false,
  }) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    var result = incomes;
    if (branchCode != null) {
      result = result.where((i) => i.branchCode == branchCode).toList();
    }
    if (activeOnly) {
      result = result.where((i) => i.annulledAt == null).toList();
    }
    return result;
  }

  @override
  Future<Income?> getIncome(IncomeCode code) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final i in incomes) {
      if (i.code == code) return i;
    }
    return null;
  }

  @override
  Future<Income> createIncome({
    required String branchCode,
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    bool exceptional = true,
    String? createdBy,
  }) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    final income = Income(
      code: 'INC-${DateTime.now().millisecondsSinceEpoch}',
      branchCode: branchCode,
      concept: concept,
      amount: amount,
      paymentMethodCode: paymentMethodCode,
      categoryCode: categoryCode,
      exceptional: exceptional,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    createdIncomes.add(income);
    return income;
  }

  @override
  Future<Income> annulIncome(IncomeCode code, {required String reason}) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    Income? found;
    for (final i in incomes) {
      if (i.code == code) found = i;
    }
    if (found == null) {
      throw const FinanceException(
        code: FinanceErrorCode.notFound,
        message: 'Ingreso no encontrado.',
      );
    }
    final existing = found;
    if (existing.annulledAt != null) {
      throw const FinanceException(
        code: FinanceErrorCode.alreadyAnnulled,
        message: 'Ya anulado.',
      );
    }
    annulledIncomes.add(code);
    return Income(
      code: existing.code,
      branchCode: existing.branchCode,
      concept: existing.concept,
      amount: existing.amount,
      paymentMethodCode: existing.paymentMethodCode,
      categoryCode: existing.categoryCode,
      exceptional: existing.exceptional,
      annulledAt: DateTime.now().toUtc().toIso8601String(),
      annulmentReason: reason,
      createdAt: existing.createdAt,
    );
  }

  @override
  Future<List<Expense>> listExpenses({
    String? branchCode,
    bool activeOnly = false,
    bool unlinkedOnly = false,
  }) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    var result = expenses;
    if (branchCode != null) {
      result = result.where((e) => e.branchCode == branchCode).toList();
    }
    if (activeOnly) {
      result = result.where((e) => e.annulledAt == null).toList();
    }
    if (unlinkedOnly) {
      result = result.where((e) => !e.linkedToCash).toList();
    }
    return result;
  }

  @override
  Future<Expense?> getExpense(ExpenseCode code) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final e in expenses) {
      if (e.code == code) return e;
    }
    return null;
  }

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
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    final expense = Expense(
      code: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
      branchCode: branchCode,
      concept: concept,
      amount: amount,
      paymentMethodCode: paymentMethodCode,
      categoryCode: categoryCode,
      cashSessionCode: cashSessionCode,
      linkedToCash: cashSessionCode != null,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    createdExpenses.add(expense);
    return expense;
  }

  @override
  Future<Expense> annulExpense(ExpenseCode code, {required String reason}) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    Expense? found;
    for (final e in expenses) {
      if (e.code == code) found = e;
    }
    if (found == null) {
      throw const FinanceException(
        code: FinanceErrorCode.notFound,
        message: 'Gasto no encontrado.',
      );
    }
    final existing = found;
    if (existing.annulledAt != null) {
      throw const FinanceException(
        code: FinanceErrorCode.alreadyAnnulled,
        message: 'Ya anulado.',
      );
    }
    annulledExpenses.add(code);
    return Expense(
      code: existing.code,
      branchCode: existing.branchCode,
      concept: existing.concept,
      amount: existing.amount,
      paymentMethodCode: existing.paymentMethodCode,
      categoryCode: existing.categoryCode,
      cashSessionCode: existing.cashSessionCode,
      linkedToCash: existing.linkedToCash,
      annulledAt: DateTime.now().toUtc().toIso8601String(),
      annulmentReason: reason,
      createdAt: existing.createdAt,
    );
  }

  @override
  Future<List<FinanceCategory>> listCategories({
    FinanceCategoryKind? kind,
    bool activeOnly = false,
  }) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    var result = categories;
    if (kind != null) {
      result = result.where((c) => c.kind == kind).toList();
    }
    if (activeOnly) {
      result = result.where((c) => c.active).toList();
    }
    return result;
  }

  @override
  Future<FinanceCategory?> getCategory(String code) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final c in categories) {
      if (c.code == code) return c;
    }
    return null;
  }

  @override
  Future<FinanceCategory> createCategory({
    required String name,
    required FinanceCategoryKind kind,
    String? code,
  }) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    if (code != null &&
        code.trim().toUpperCase() == FinanceCategory.salesCategoryCode) {
      throw const FinanceException(
        code: FinanceErrorCode.implicitCategoryNotEditable,
        message: 'Código VENTAS reservado.',
      );
    }
    createdCategories.add(name);
    return FinanceCategory(
      code: code ?? 'CAT-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      kind: kind,
      implicit: false,
      active: true,
    );
  }

  @override
  Future<FinanceCategory> archiveCategory(String code) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    FinanceCategory? found;
    for (final c in categories) {
      if (c.code == code) found = c;
    }
    if (found == null) {
      throw const FinanceException(
        code: FinanceErrorCode.notFound,
        message: 'Categoría no encontrada.',
      );
    }
    final existing = found;
    if (existing.implicit) {
      throw const FinanceException(
        code: FinanceErrorCode.implicitCategoryNotEditable,
        message: 'Categoría implícita.',
      );
    }
    archivedCategories.add(code);
    return existing;
  }

  @override
  Future<FinanceSummaryResult> getSummary({
    required String branchCode,
    DateTime? from,
    DateTime? to,
  }) async {
    if (shouldThrow) {
      throw const FinanceException(
        code: FinanceErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return summary ??
        const FinanceSummaryResult(
          commercialIncome: 0,
          cogs: 0,
          grossProfit: 0,
          grossProfitEstimated: false,
          operatingExpenses: 0,
          netProfit: 0,
          cashFlow: 0,
          unlinkedExpenses: 0,
        );
  }
}

Income _income({
  required String code,
  required String branchCode,
  required String concept,
  required num amount,
  String? categoryCode,
  String? annulledAt,
}) =>
    Income(
      code: code,
      branchCode: branchCode,
      concept: concept,
      amount: amount,
      paymentMethodCode: 'EFECTIVO',
      categoryCode: categoryCode,
      exceptional: true,
      annulledAt: annulledAt,
      createdAt: '2026-12-09T09:00:00.000Z',
    );

Expense _expense({
  required String code,
  required String branchCode,
  required String concept,
  required num amount,
  String? categoryCode,
  CashSessionCode? cashSessionCode,
  required bool linkedToCash,
  String? annulledAt,
}) =>
    Expense(
      code: code,
      branchCode: branchCode,
      concept: concept,
      amount: amount,
      paymentMethodCode: 'EFECTIVO',
      categoryCode: categoryCode,
      cashSessionCode: cashSessionCode,
      linkedToCash: linkedToCash,
      annulledAt: annulledAt,
      createdAt: '2026-12-09T09:00:00.000Z',
    );

FinanceCategory _category({
  required String code,
  required String name,
  required FinanceCategoryKind kind,
  bool implicit = false,
  bool active = true,
}) =>
    FinanceCategory(
      code: code,
      name: name,
      kind: kind,
      implicit: implicit,
      active: active,
    );

Future<SessionViewModel> _buildSession({String? activeBranch}) async {
  final svm = SessionViewModel(
    MockAuthRepository(
      user: const AuthUser(
        code: 'EMP-001',
        name: 'Ana',
        rol: 'ROL-ADMIN',
        branches: <String>['SUC-001'],
        cuentaBloqueada: false,
        intentosFallidos: 0,
      ),
      session: activeBranch != null
          ? Session(
              id: 'SES-001',
              accountCode: 'EMP-001',
              roleCode: 'ROL-ADMIN',
              activeBranchCode: activeBranch,
              startedAt: '2026-12-09T09:00:00.000Z',
              expiresAt: '2026-12-10T09:00:00.000Z',
              lastActivityAt: '2026-12-09T09:00:00.000Z',
              status: SessionStatus.active,
            )
          : null,
    ),
  );
  await svm.load();
  svm.setSessionData(
    role: const Role(
      code: 'ROL-ADMIN',
      name: 'Administrador',
      kind: RoleKind.predefined,
      description: 'Admin',
      permissions: <PermissionKey>[],
      scope: RoleScope(
        branches: ScopeBranches.active,
        sales: SalesScope.consolidated,
        showCosts: true,
        customizeWidgets: true,
        showDestructive: true,
        configureNotifications: true,
      ),
      editable: true,
      deletable: true,
      accountsCount: 0,
      createdAt: '2026-12-09T09:00:00.000Z',
    ),
    account: const Account(
      code: 'EMP-001',
      status: AccountStatus.active,
      failedAttempts: 0,
      pinFailedAttempts: 0,
    ),
  );
  return svm;
}

void main() {
  group('FinanceViewModel — ingresos, gastos, anulación y resumen', () {
    test('carga ingresos, gastos y categorías de la sucursal activa', () async {
      final repo = MockFinanceRepository(
        incomes: <Income>[
          _income(
            code: 'INC-001',
            branchCode: 'SUC-001',
            concept: 'Venta exceptional',
            amount: 100,
          ),
        ],
        expenses: <Expense>[
          _expense(
            code: 'EXP-001',
            branchCode: 'SUC-001',
            concept: 'Gasto oficina',
            amount: 50,
            linkedToCash: true,
          ),
        ],
        categories: <FinanceCategory>[
          _category(code: 'CAT-001', name: 'Gastos', kind: FinanceCategoryKind.gasto),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      await svm.load();

      expect(svm.incomes, hasLength(1));
      expect(svm.expenses, hasLength(1));
      expect(svm.categories, hasLength(1));
      expect(svm.activeBranch, 'SUC-001');
    });

    test('load con sucursal vacía deja listas vacías', () async {
      final repo = MockFinanceRepository();
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: null));

      await svm.load();

      expect(svm.incomes, isEmpty);
      expect(svm.expenses, isEmpty);
      expect(svm.categories, isEmpty);
    });

    test('createIncome registra ingreso excepcional', () async {
      final repo = MockFinanceRepository();
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final income = await svm.createIncome(
        concept: 'Ingreso extra',
        amount: 200,
        paymentMethodCode: 'TARJETA',
        categoryCode: 'CAT-001',
      );

      expect(repo.createdIncomes, hasLength(1));
      expect(income.concept, 'Ingreso extra');
      expect(income.amount, 200);
      expect(income.exceptional, isTrue);
    });

    test('createIncome lanza excepción sin sucursal activa', () async {
      final repo = MockFinanceRepository();
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: null));

      expect(
        () => svm.createIncome(
          concept: 'Test',
          amount: 100,
          paymentMethodCode: 'EFECTIVO',
        ),
        throwsA(isA<FinanceException>()),
      );
    });

    test('annulIncome anula ingreso con motivo', () async {
      final repo = MockFinanceRepository(
        incomes: <Income>[
          _income(
            code: 'INC-001',
            branchCode: 'SUC-001',
            concept: 'Test',
            amount: 100,
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final result = await svm.annulIncome('INC-001', reason: 'Error de captura');

      expect(repo.annulledIncomes, equals(<IncomeCode>['INC-001']));
      expect(result.annulmentReason, 'Error de captura');
      expect(result.annulledAt, isNotNull);
    });

    test('annulIncome lanza excepción si ya fue anulado', () async {
      final repo = MockFinanceRepository(
        incomes: <Income>[
          _income(
            code: 'INC-001',
            branchCode: 'SUC-001',
            concept: 'Test',
            amount: 100,
            annulledAt: '2026-12-09T08:00:00.000Z',
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      expect(
        () => svm.annulIncome('INC-001', reason: 'Test'),
        throwsA(isA<FinanceException>()),
      );
    });

    test('createExpense registra gasto vinculado a caja', () async {
      final repo = MockFinanceRepository();
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final expense = await svm.createExpense(
        concept: 'Compra insumos',
        amount: 150,
        paymentMethodCode: 'EFECTIVO',
        cashSessionCode: 'CS-001',
      );

      expect(repo.createdExpenses, hasLength(1));
      expect(expense.linkedToCash, isTrue);
      expect(expense.cashSessionCode, 'CS-001');
    });

    test('createExpense registra gasto sin vincular a caja (no vinculado)', () async {
      final repo = MockFinanceRepository();
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final expense = await svm.createExpense(
        concept: 'Gasto sin caja',
        amount: 80,
        paymentMethodCode: 'EFECTIVO',
      );

      expect(expense.linkedToCash, isFalse);
      expect(expense.cashSessionCode, isNull);
    });

    test('unlinkedExpenses cuenta gastos sin caja', () async {
      final repo = MockFinanceRepository(
        expenses: <Expense>[
          _expense(
            code: 'EXP-001',
            branchCode: 'SUC-001',
            concept: 'Vinculado',
            amount: 50,
            cashSessionCode: 'CS-001',
            linkedToCash: true,
          ),
          _expense(
            code: 'EXP-002',
            branchCode: 'SUC-001',
            concept: 'No vinculado',
            amount: 30,
            linkedToCash: false,
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));
      await svm.load();

      expect(svm.unlinkedExpenses, 1);
    });

    test('annulExpense anula gasto con motivo', () async {
      final repo = MockFinanceRepository(
        expenses: <Expense>[
          _expense(
            code: 'EXP-001',
            branchCode: 'SUC-001',
            concept: 'Test',
            amount: 50,
            linkedToCash: true,
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final result = await svm.annulExpense('EXP-001', reason: 'Duplicate');

      expect(repo.annulledExpenses, equals(<ExpenseCode>['EXP-001']));
      expect(result.annulmentReason, 'Duplicate');
      expect(result.annulledAt, isNotNull);
    });

    test('annulExpense lanza excepción si ya fue anulado', () async {
      final repo = MockFinanceRepository(
        expenses: <Expense>[
          _expense(
            code: 'EXP-001',
            branchCode: 'SUC-001',
            concept: 'Test',
            amount: 50,
            linkedToCash: true,
            annulledAt: '2026-12-09T08:00:00.000Z',
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      expect(
        () => svm.annulExpense('EXP-001', reason: 'Test'),
        throwsA(isA<FinanceException>()),
      );
    });

    test('getSummary separa ingreso comercial de flujo de efectivo (T9)', () async {
      final repo = MockFinanceRepository(
        summary: const FinanceSummaryResult(
          commercialIncome: 1000,
          cogs: 400,
          grossProfit: 600,
          grossProfitEstimated: false,
          operatingExpenses: 200,
          netProfit: 400,
          cashFlow: 350,
          unlinkedExpenses: 2,
        ),
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final result = await svm.getSummary();

      expect(result.commercialIncome, 1000);
      expect(result.cashFlow, 350);
      expect(result.netProfit, 400);
      expect(result.unlinkedExpenses, 2);
      // T9: ingreso comercial y flujo de efectivo son distintos
      expect(result.commercialIncome, isNot(equals(result.cashFlow)));
    });

    test('filteredIncomes filtra por categoría', () async {
      final repo = MockFinanceRepository(
        incomes: <Income>[
          _income(
            code: 'INC-001',
            branchCode: 'SUC-001',
            concept: 'Ingreso A',
            amount: 100,
            categoryCode: 'CAT-001',
          ),
          _income(
            code: 'INC-002',
            branchCode: 'SUC-001',
            concept: 'Ingreso B',
            amount: 200,
            categoryCode: 'CAT-002',
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));
      await svm.load();

      svm.setCategoryFilter('CAT-001');

      expect(svm.filteredIncomes, hasLength(1));
      expect(svm.filteredIncomes.first.concept, 'Ingreso A');
    });

    test('filteredExpenses filtra por búsqueda', () async {
      final repo = MockFinanceRepository(
        expenses: <Expense>[
          _expense(
            code: 'EXP-001',
            branchCode: 'SUC-001',
            concept: 'Compra insumos',
            amount: 50,
            linkedToCash: true,
          ),
          _expense(
            code: 'EXP-002',
            branchCode: 'SUC-001',
            concept: 'Pago servicios',
            amount: 30,
            linkedToCash: false,
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));
      await svm.load();

      svm.setSearchQuery('servicios');

      expect(svm.filteredExpenses, hasLength(1));
      expect(svm.filteredExpenses.first.concept, 'Pago servicios');
    });

    test('salesCategory devuelve categoría implícita VENTAS', () async {
      final repo = MockFinanceRepository(
        categories: <FinanceCategory>[
          _category(
            code: FinanceCategory.salesCategoryCode,
            name: 'Ventas',
            kind: FinanceCategoryKind.ingreso,
            implicit: true,
          ),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));
      await svm.load();

      expect(svm.salesCategory?.code, FinanceCategory.salesCategoryCode);
      expect(svm.salesCategory?.implicit, isTrue);
    });

    test('dispose limpia el estado', () async {
      final repo = MockFinanceRepository(
        incomes: <Income>[
          _income(code: 'INC-001', branchCode: 'SUC-001', concept: 'Test', amount: 100),
        ],
      );
      final svm = FinanceViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));
      await svm.load();

      svm.dispose();

      expect(svm.incomes, isEmpty);
      expect(svm.expenses, isEmpty);
      expect(svm.summary, isNull);
    });
  });
}
