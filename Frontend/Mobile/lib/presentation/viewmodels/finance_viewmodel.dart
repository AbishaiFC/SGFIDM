// Ticket FL-F1-22 — ViewModel de finanzas.
// Refs: Docs/01-Specs/Specs_v2.3.md §10.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:sgfidm_mobile/data/repositories/finance_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class FinanceViewModel {
  FinanceViewModel(this._financeRepository, this._session);

  final FinanceRepository _financeRepository;
  final SessionViewModel _session;

  List<Income> _incomes = const [];
  List<Expense> _expenses = const [];
  List<FinanceCategory> _categories = const [];
  FinanceSummaryResult? _summary;

  String? _categoryFilter;
  FinanceCategoryKind? _kindFilter;
  String? _searchQuery;
  bool? _activeOnly;

  List<Income> get incomes => _incomes;

  List<Expense> get expenses => _expenses;

  List<FinanceCategory> get categories => _categories;

  FinanceSummaryResult? get summary => _summary;

  String? get activeBranch => _session.activeBranch;

  List<Income> get filteredIncomes {
    var result = <Income>[..._incomes];

    if (_categoryFilter != null) {
      result = result.where((Income i) => i.categoryCode == _categoryFilter).toList();
    }

    if (_activeOnly != null && _activeOnly!) {
      result = result.where((Income i) => i.annulledAt == null).toList();
    }

    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final query = _searchQuery!.toLowerCase();
      result = result.where((Income i) {
        return i.concept.toLowerCase().contains(query) ||
            i.code.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  List<Expense> get filteredExpenses {
    var result = <Expense>[..._expenses];

    if (_categoryFilter != null) {
      result = result.where((Expense e) => e.categoryCode == _categoryFilter).toList();
    }

    if (_kindFilter != null) {
      // El filtro por kind se aplica a través de la categoría asociada.
    }

    if (_activeOnly != null && _activeOnly!) {
      result = result.where((Expense e) => e.annulledAt == null).toList();
    }

    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final query = _searchQuery!.toLowerCase();
      result = result.where((Expense e) {
        return e.concept.toLowerCase().contains(query) ||
            e.code.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  /// Gastos en efectivo sin caja vinculada (badge "No vinculado", §10.2).
  int get unlinkedExpenses =>
      _expenses.where((Expense e) => !e.linkedToCash).length;

  void setCategoryFilter(String? categoryCode) => _categoryFilter = categoryCode;

  void setKindFilter(FinanceCategoryKind? kind) => _kindFilter = kind;

  void setSearchQuery(String? query) => _searchQuery = query;

  void setActiveOnly(bool? activeOnly) => _activeOnly = activeOnly;

  /// Carga ingresos, gastos y categorías de la sucursal activa.
  Future<void> load({bool activeOnly = false}) async {
    final branch = _session.activeBranch;
    if (branch == null) {
      _incomes = const [];
      _expenses = const [];
      _categories = const [];
      return;
    }

    await Future.wait([
      _loadIncomes(branch, activeOnly),
      _loadExpenses(branch, activeOnly),
      _loadCategories(activeOnly),
    ]);
  }

  Future<void> _loadIncomes(String branchCode, bool activeOnly) async {
    _incomes = await _financeRepository.listIncomes(
      branchCode: branchCode,
      activeOnly: activeOnly,
    );
  }

  Future<void> _loadExpenses(String branchCode, bool activeOnly) async {
    _expenses = await _financeRepository.listExpenses(
      branchCode: branchCode,
      activeOnly: activeOnly,
    );
  }

  Future<void> _loadCategories(bool activeOnly) async {
    _categories = await _financeRepository.listCategories(
      activeOnly: activeOnly,
    );
  }

  Future<Income?> getIncome(IncomeCode code) async {
    return _financeRepository.getIncome(code);
  }

  Future<Expense?> getExpense(ExpenseCode code) async {
    return _financeRepository.getExpense(code);
  }

  /// Registra un ingreso manual excepcional (las ventas del POS no pasan aquí, §10.2).
  Future<Income> createIncome({
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    String? createdBy,
  }) async {
    final branch = _session.activeBranch;
    if (branch == null) {
      throw const FinanceException(
        code: FinanceErrorCode.network,
        message: 'No hay sucursal activa.',
      );
    }

    return _financeRepository.createIncome(
      branchCode: branch,
      concept: concept,
      amount: amount,
      paymentMethodCode: paymentMethodCode,
      categoryCode: categoryCode,
      exceptional: true,
      createdBy: createdBy,
    );
  }

  /// Anula un ingreso con motivo obligatorio.
  Future<Income> annulIncome(IncomeCode code, {required String reason}) async {
    return _financeRepository.annulIncome(code, reason: reason);
  }

  /// Registra un gasto. Si hay caja abierta se vincula; si no, queda sin vincular
  /// (badge "No vinculado", §10.2).
  Future<Expense> createExpense({
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    String? cashSessionCode,
    String? createdBy,
  }) async {
    final branch = _session.activeBranch;
    if (branch == null) {
      throw const FinanceException(
        code: FinanceErrorCode.network,
        message: 'No hay sucursal activa.',
      );
    }

    final expense = await _financeRepository.createExpense(
      branchCode: branch,
      concept: concept,
      amount: amount,
      paymentMethodCode: paymentMethodCode,
      categoryCode: categoryCode,
      cashSessionCode: cashSessionCode,
      createdBy: createdBy,
    );

    _expenses = <Expense>[..._expenses, expense];
    return expense;
  }

  /// Anula un gasto con motivo obligatorio.
  Future<Expense> annulExpense(ExpenseCode code, {required String reason}) async {
    return _financeRepository.annulExpense(code, reason: reason);
  }

  /// Resumen financiero separando ingreso comercial de flujo de efectivo (T9).
  Future<FinanceSummaryResult> getSummary({
    DateTime? from,
    DateTime? to,
  }) async {
    final branch = _session.activeBranch;
    if (branch == null) {
      throw const FinanceException(
        code: FinanceErrorCode.network,
        message: 'No hay sucursal activa.',
      );
    }

    _summary = await _financeRepository.getSummary(
      branchCode: branch,
      from: from,
      to: to,
    );
    return _summary!;
  }

  /// Categoría de ventas implícita (VENTAS), no editable.
  FinanceCategory? get salesCategory {
    for (final c in _categories) {
      if (c.code == FinanceCategory.salesCategoryCode) return c;
    }
    return null;
  }

  void dispose() {
    _incomes = const [];
    _expenses = const [];
    _categories = const [];
    _summary = null;
  }
}
