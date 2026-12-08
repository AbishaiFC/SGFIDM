// Ticket FL-F1-12 — Repositorio de finanzas.
// Refs: Docs/01-Specs/Specs_v2.3.md §10.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/operations.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum FinanceErrorCode {
  notFound,
  alreadyAnnulled,
  implicitCategoryNotEditable,
  invalidCategoryKind,
  network,
  server,
  unknown,
}

class FinanceException implements Exception {
  const FinanceException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final FinanceErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'FinanceException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// DTO de categoría financiera
// ---------------------------------------------------------------------------

enum FinanceCategoryKind { ingreso, gasto }

/// Categoría financiera global (§10.2).
/// La categoría "Ventas" (code: VENTAS) es implícita y no editable.
class FinanceCategory {
  const FinanceCategory({
    required this.code,
    required this.name,
    required this.kind,
    required this.implicit,
    required this.active,
  });

  final String code;
  final String name;
  final FinanceCategoryKind kind;

  /// Categoría implícita ("Ventas") → no editable ni archivable.
  final bool implicit;
  final bool active;

  /// Código reservado para la categoría implícita de ventas.
  static const String salesCategoryCode = 'VENTAS';

  factory FinanceCategory.fromJson(Map<String, dynamic> json) =>
      FinanceCategory(
        code: json['code'] as String,
        name: json['name'] as String,
        kind: (json['kind'] as String) == 'ingreso'
            ? FinanceCategoryKind.ingreso
            : FinanceCategoryKind.gasto,
        implicit: (json['implicit'] as bool?) ?? false,
        active: (json['active'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'name': name,
    'kind': kind == FinanceCategoryKind.ingreso ? 'ingreso' : 'gasto',
    'implicit': implicit,
    'active': active,
  };
}

// ---------------------------------------------------------------------------
// DTO de resumen financiero (§10.2 / §5.6)
// ---------------------------------------------------------------------------

/// Separa estrictamente ingreso comercial (ventas) de flujo de efectivo (caja).
class FinanceSummaryResult {
  const FinanceSummaryResult({
    required this.commercialIncome,
    required this.cogs,
    required this.grossProfit,
    required this.grossProfitEstimated,
    required this.operatingExpenses,
    required this.netProfit,
    required this.cashFlow,
    required this.unlinkedExpenses,
  });

  /// Suma de ventas confirmadas (ingreso comercial).
  final num commercialIncome;

  /// Costo de mercancía vendida (costo congelado en línea de venta, §10.2).
  final num cogs;

  /// grossProfit = commercialIncome − cogs
  final num grossProfit;

  /// true si algún producto no tenía costo registrado (§10.2).
  final bool grossProfitEstimated;

  /// Suma de gastos activos (no anulados).
  final num operatingExpenses;

  /// netProfit = grossProfit − operatingExpenses
  final num netProfit;

  /// Flujo de efectivo calculado desde caja, no desde ventas (§10.2).
  final num cashFlow;

  /// Número de gastos en efectivo sin caja vinculada (badge "No vinculado").
  final int unlinkedExpenses;
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class FinanceRepository {
  // --- Ingresos ---

  Future<List<Income>> listIncomes({
    String? branchCode,
    bool activeOnly = false,
  });

  Future<Income?> getIncome(IncomeCode code);

  /// Registra un ingreso manual (excepcional). Las ventas del POS no se
  /// registran aquí (§10.2).
  Future<Income> createIncome({
    required String branchCode,
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    bool exceptional = true,
    String? createdBy,
  });

  /// Anula un ingreso. Inmutable: no se modifica, solo se anula con motivo.
  /// Lanza [FinanceException.alreadyAnnulled] si ya fue anulado.
  Future<Income> annulIncome(IncomeCode code, {required String reason});

  // --- Gastos ---

  Future<List<Expense>> listExpenses({
    String? branchCode,
    bool activeOnly = false,
    bool unlinkedOnly = false,
  });

  Future<Expense?> getExpense(ExpenseCode code);

  /// Registra un gasto. Si hay caja abierta → `linkedToCash: true`;
  /// si no hay → `linkedToCash: false` (badge "No vinculado", §10.2).
  Future<Expense> createExpense({
    required String branchCode,
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    String? cashSessionCode,
    String? createdBy,
  });

  /// Anula un gasto con motivo obligatorio.
  /// Lanza [FinanceException.alreadyAnnulled] si ya fue anulado.
  Future<Expense> annulExpense(ExpenseCode code, {required String reason});

  // --- Categorías financieras ---

  Future<List<FinanceCategory>> listCategories({
    FinanceCategoryKind? kind,
    bool activeOnly = false,
  });

  Future<FinanceCategory?> getCategory(String code);

  /// Crea una categoría. Lanza [FinanceException.implicitCategoryNotEditable]
  /// si se intenta usar el code reservado 'VENTAS'.
  Future<FinanceCategory> createCategory({
    required String name,
    required FinanceCategoryKind kind,
    String? code,
  });

  /// Archiva una categoría.
  /// Lanza [FinanceException.implicitCategoryNotEditable] si es implícita.
  Future<FinanceCategory> archiveCategory(String code);

  // --- Resumen financiero ---

  /// Calcula el resumen financiero para una sucursal y período.
  /// Separa ingreso comercial de flujo de efectivo (§10.2).
  Future<FinanceSummaryResult> getSummary({
    required String branchCode,
    DateTime? from,
    DateTime? to,
  });
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpFinanceRepository implements FinanceRepository {
  HttpFinanceRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  // -------------------------------------------------------------------------
  // Ingresos
  // -------------------------------------------------------------------------

  @override
  Future<List<Income>> listIncomes({
    String? branchCode,
    bool activeOnly = false,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.incomes}',
    );
    Iterable<Income> incomes =
        _asMapList(response.data).map(Income.fromJson);

    if (branchCode != null) {
      incomes =
          incomes.where((Income i) => i.branchCode == branchCode);
    }
    if (activeOnly) {
      incomes = incomes.where((Income i) => i.annulledAt == null);
    }
    return incomes.toList();
  });

  @override
  Future<Income?> getIncome(IncomeCode code) => _guard(() async {
    try {
      final Response<dynamic> response =
          await _api.get('/${ApiResources.incomes}/$code');
      if (response.data == null) return null;
      return Income.fromJson(_asMap(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<Income> createIncome({
    required String branchCode,
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    bool exceptional = true,
    String? createdBy,
  }) => _guard(() async {
    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.post(
      '/${ApiResources.incomes}',
      data: <String, dynamic>{
        'branchCode': branchCode,
        'concept': concept.trim(),
        'amount': amount,
        'paymentMethodCode': paymentMethodCode,
        'categoryCode': categoryCode,
        'exceptional': exceptional,
        'createdAt': now,
        'createdBy': createdBy,
      },
    );
    return Income.fromJson(_asMap(response.data));
  });

  @override
  Future<Income> annulIncome(
    IncomeCode code, {
    required String reason,
  }) => _guard(() async {
    final Income? existing = await getIncome(code);
    if (existing == null) {
      throw FinanceException(
        code: FinanceErrorCode.notFound,
        message: 'Ingreso $code no encontrado.',
      );
    }
    if (existing.annulledAt != null) {
      throw FinanceException(
        code: FinanceErrorCode.alreadyAnnulled,
        message: 'El ingreso $code ya fue anulado.',
      );
    }
    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.incomes}/$code',
      data: <String, dynamic>{
        'annulledAt': now,
        'annulmentReason': reason.trim(),
        'updatedAt': now,
      },
    );
    return Income.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Gastos
  // -------------------------------------------------------------------------

  @override
  Future<List<Expense>> listExpenses({
    String? branchCode,
    bool activeOnly = false,
    bool unlinkedOnly = false,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.expenses}',
    );
    Iterable<Expense> expenses =
        _asMapList(response.data).map(Expense.fromJson);

    if (branchCode != null) {
      expenses =
          expenses.where((Expense e) => e.branchCode == branchCode);
    }
    if (activeOnly) {
      expenses = expenses.where((Expense e) => e.annulledAt == null);
    }
    // "No vinculado" (§10.2): gasto en efectivo sin caja abierta.
    if (unlinkedOnly) {
      expenses = expenses.where((Expense e) => !e.linkedToCash);
    }
    return expenses.toList();
  });

  @override
  Future<Expense?> getExpense(ExpenseCode code) => _guard(() async {
    try {
      final Response<dynamic> response =
          await _api.get('/${ApiResources.expenses}/$code');
      if (response.data == null) return null;
      return Expense.fromJson(_asMap(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<Expense> createExpense({
    required String branchCode,
    required String concept,
    required num amount,
    required String paymentMethodCode,
    String? categoryCode,
    String? cashSessionCode,
    String? createdBy,
  }) => _guard(() async {
    // Si hay cashSessionCode → linkedToCash: true; si no → false (§10.2).
    final bool linkedToCash = cashSessionCode != null;
    final String now = DateTime.now().toUtc().toIso8601String();

    final Response<dynamic> response = await _api.post(
      '/${ApiResources.expenses}',
      data: <String, dynamic>{
        'branchCode': branchCode,
        'concept': concept.trim(),
        'amount': amount,
        'paymentMethodCode': paymentMethodCode,
        'categoryCode': categoryCode,
        'cashSessionCode': cashSessionCode,
        'linkedToCash': linkedToCash,
        'createdAt': now,
        'createdBy': createdBy,
      },
    );
    return Expense.fromJson(_asMap(response.data));
  });

  @override
  Future<Expense> annulExpense(
    ExpenseCode code, {
    required String reason,
  }) => _guard(() async {
    final Expense? existing = await getExpense(code);
    if (existing == null) {
      throw FinanceException(
        code: FinanceErrorCode.notFound,
        message: 'Gasto $code no encontrado.',
      );
    }
    if (existing.annulledAt != null) {
      throw FinanceException(
        code: FinanceErrorCode.alreadyAnnulled,
        message: 'El gasto $code ya fue anulado.',
      );
    }
    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.expenses}/$code',
      data: <String, dynamic>{
        'annulledAt': now,
        'annulmentReason': reason.trim(),
        'updatedAt': now,
      },
    );
    return Expense.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Categorías financieras
  // -------------------------------------------------------------------------

  @override
  Future<List<FinanceCategory>> listCategories({
    FinanceCategoryKind? kind,
    bool activeOnly = false,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.financeCategories}',
    );
    Iterable<FinanceCategory> cats =
        _asMapList(response.data).map(FinanceCategory.fromJson);
    if (kind != null) {
      cats = cats.where((FinanceCategory c) => c.kind == kind);
    }
    if (activeOnly) {
      cats = cats.where((FinanceCategory c) => c.active);
    }
    return cats.toList();
  });

  @override
  Future<FinanceCategory?> getCategory(String code) => _guard(() async {
    try {
      final Response<dynamic> response = await _api.get(
        '/${ApiResources.financeCategories}/$code',
      );
      if (response.data == null) return null;
      return FinanceCategory.fromJson(_asMap(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<FinanceCategory> createCategory({
    required String name,
    required FinanceCategoryKind kind,
    String? code,
  }) => _guard(() async {
    // El código reservado 'VENTAS' no puede usarse (categoría implícita).
    if (code != null &&
        code.trim().toUpperCase() == FinanceCategory.salesCategoryCode) {
      throw const FinanceException(
        code: FinanceErrorCode.implicitCategoryNotEditable,
        message:
            'El código "VENTAS" está reservado para la categoría implícita de ventas.',
      );
    }
    final Response<dynamic> response = await _api.post(
      '/${ApiResources.financeCategories}',
      data: <String, dynamic>{
        'name': name.trim(),
        'kind': kind == FinanceCategoryKind.ingreso ? 'ingreso' : 'gasto',
        'implicit': false,
        'active': true,
        if (code != null) 'code': code.trim().toUpperCase(),
      },
    );
    return FinanceCategory.fromJson(_asMap(response.data));
  });

  @override
  Future<FinanceCategory> archiveCategory(String code) => _guard(() async {
    final FinanceCategory? existing = await getCategory(code);
    if (existing == null) {
      throw FinanceException(
        code: FinanceErrorCode.notFound,
        message: 'Categoría $code no encontrada.',
      );
    }
    if (existing.implicit) {
      throw FinanceException(
        code: FinanceErrorCode.implicitCategoryNotEditable,
        message:
            'La categoría implícita "${existing.name}" no se puede archivar.',
      );
    }
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.financeCategories}/$code',
      data: <String, dynamic>{'active': false},
    );
    return FinanceCategory.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Resumen financiero (§10.2)
  // -------------------------------------------------------------------------

  @override
  Future<FinanceSummaryResult> getSummary({
    required String branchCode,
    DateTime? from,
    DateTime? to,
  }) => _guard(() async {
    // --- Ingreso comercial desde la colección de ventas ---
    final Response<dynamic> salesResp =
        await _api.get('/${ApiResources.sales}');
    final List<Map<String, dynamic>> allSales = _asMapList(salesResp.data);

    num commercialIncome = 0;
    num cogs = 0;
    bool grossProfitEstimated = false;

    for (final Map<String, dynamic> raw in allSales) {
      if (raw['branchCode'] != branchCode) continue;
      if (raw['status'] != 'confirmada') continue;
      if (!_inPeriod(raw['confirmedAt'] as String?, from, to)) continue;

      commercialIncome += (raw['total'] as num?) ?? 0;

      final List<dynamic> lines =
          raw['lines'] as List<dynamic>? ?? <dynamic>[];
      for (final dynamic lineRaw in lines) {
        final Map<String, dynamic> line =
            (lineRaw as Map).cast<String, dynamic>();
        final num? unitCost = line['unitCost'] as num?;
        final num qty = (line['quantity'] as num?) ?? 0;
        if (unitCost == null) {
          grossProfitEstimated = true;
        } else {
          cogs += unitCost * qty;
        }
      }
    }

    final num grossProfit = commercialIncome - cogs;

    // --- Gastos operativos (no anulados) ---
    final List<Expense> expenses = await listExpenses(
      branchCode: branchCode,
      activeOnly: true,
    );
    final Iterable<Expense> periodExpenses = expenses.where(
      (Expense e) => _inPeriod(e.createdAt, from, to),
    );
    num operatingExpenses = 0;
    int unlinkedCount = 0;
    for (final Expense e in periodExpenses) {
      operatingExpenses += e.amount;
      if (!e.linkedToCash) unlinkedCount++;
    }

    final num netProfit = grossProfit - operatingExpenses;

    // --- Flujo de efectivo desde caja (§10.2) ---
    // cash flow = ingresos en efectivo − salidas en efectivo (movimientos de caja)
    final Response<dynamic> movementsResp =
        await _api.get('/${ApiResources.cashMovements}');
    final List<Map<String, dynamic>> allMovements =
        _asMapList(movementsResp.data);

    // Sesiones de la sucursal.
    final Response<dynamic> sessionsResp =
        await _api.get('/${ApiResources.cashSessions}');
    final Set<String> branchSessionCodes = _asMapList(sessionsResp.data)
        .where((Map<String, dynamic> s) => s['branchCode'] == branchCode)
        .map((Map<String, dynamic> s) => s['code'] as String)
        .toSet();

    num cashFlow = 0;
    for (final Map<String, dynamic> m in allMovements) {
      if (!(m['affectsPhysicalCash'] as bool? ?? false)) continue;
      if (!branchSessionCodes.contains(m['cashSessionCode'] as String?)) {
        continue;
      }
      if (!_inPeriod(m['createdAt'] as String?, from, to)) continue;

      final String type = (m['type'] as String?) ?? '';
      final num amount = (m['amount'] as num?) ?? 0;

      switch (type) {
        case 'fondo-inicial':
        case 'venta-efectivo':
        case 'entrada-manual':
          cashFlow += amount;
        case 'cancelacion-efectivo':
        case 'reembolso-efectivo':
        case 'salida-manual':
          cashFlow -= amount;
        case 'contrario':
          // contrario invierte el signo; buscar el movimiento original.
          final String? reversesCode = m['reversesCode'] as String?;
          if (reversesCode != null) {
            final Map<String, dynamic>? orig = allMovements
                .where((Map<String, dynamic> o) => o['code'] == reversesCode)
                .firstOrNull;
            if (orig != null) {
              final String origType = (orig['type'] as String?) ?? '';
              switch (origType) {
                case 'venta-efectivo':
                case 'entrada-manual':
                  cashFlow -= amount;
                case 'cancelacion-efectivo':
                case 'reembolso-efectivo':
                case 'salida-manual':
                  cashFlow += amount;
                default:
                  break;
              }
            }
          }
      }
    }

    return FinanceSummaryResult(
      commercialIncome: commercialIncome,
      cogs: cogs,
      grossProfit: grossProfit,
      grossProfitEstimated: grossProfitEstimated,
      operatingExpenses: operatingExpenses,
      netProfit: netProfit,
      cashFlow: cashFlow,
      unlinkedExpenses: unlinkedCount,
    );
  });

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  /// true si [isoDate] está dentro del período [from]..[to] (ambos opcionales).
  static bool _inPeriod(String? isoDate, DateTime? from, DateTime? to) {
    if (isoDate == null) return false;
    if (from == null && to == null) return true;
    final DateTime dt = DateTime.parse(isoDate);
    if (from != null && dt.isBefore(from)) return false;
    if (to != null && dt.isAfter(to)) return false;
    return true;
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const FinanceException(
      code: FinanceErrorCode.server,
      message: 'Respuesta de finanzas inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const FinanceException(
      code: FinanceErrorCode.server,
      message: 'Lista de finanzas inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FinanceException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw FinanceException(
        code: FinanceErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  FinanceException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error en repositorio de finanzas');

    if (status == 404) {
      return FinanceException(
        code: FinanceErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return FinanceException(
        code: FinanceErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return FinanceException(
        code: FinanceErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return FinanceException(
      code: FinanceErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
