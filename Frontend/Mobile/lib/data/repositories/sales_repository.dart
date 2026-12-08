// Ticket FL-F1-10 — Repositorio de ventas y operaciones pendientes.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.6, §8.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/operations.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum SaleErrorCode {
  notFound,
  alreadyConfirmed,
  alreadyCancelled,
  alreadyReturned,
  emptyLines,
  invalidReturn,
  network,
  server,
  unknown,
}

class SaleException implements Exception {
  const SaleException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final SaleErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'SaleException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// DTO de devolución
// ---------------------------------------------------------------------------

/// Resultado de procesar una devolución (§8.2).
class ReturnResult {
  const ReturnResult({
    required this.code,
    required this.originalSaleCode,
    required this.lines,
    required this.refundAmount,
    required this.refundMethodCode,
    required this.createdAt,
    this.createdBy,
  });

  final String code;
  final SaleCode originalSaleCode;
  final List<SaleLine> lines;
  final num refundAmount;
  final String refundMethodCode;
  final String createdAt;
  final String? createdBy;

  factory ReturnResult.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> map = (json as Map).cast<String, dynamic>();
    return ReturnResult(
      code: map['code'] as String,
      originalSaleCode: map['originalSaleCode'] as String,
      lines: (map['lines'] as List<dynamic>)
          .map(
            (dynamic l) =>
                SaleLine.fromJson((l as Map).cast<String, dynamic>()),
          )
          .toList(),
      refundAmount: map['refundAmount'] as num,
      refundMethodCode: map['refundMethodCode'] as String,
      createdAt: map['createdAt'] as String,
      createdBy: map['createdBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'originalSaleCode': originalSaleCode,
    'lines': lines.map((SaleLine l) => l.toJson()).toList(),
    'refundAmount': refundAmount,
    'refundMethodCode': refundMethodCode,
    'createdAt': createdAt,
    'createdBy': createdBy,
  };
}

// ---------------------------------------------------------------------------
// DTO de línea de carrito (precio/costo congelados en el momento de agregar)
// ---------------------------------------------------------------------------

/// O2: una operación pendiente es un carrito interumpido, separado de la venta.
/// Los precios y costos se congelan en el momento de agregar la línea (O8).
class CartLine {
  const CartLine({
    required this.productCode,
    required this.quantity,
    required this.frozenUnitPrice,
    this.frozenUnitCost,
    required this.discount,
  });

  final String productCode;
  final int quantity;

  /// Precio congelado en el momento de agregar al carrito (O8).
  final num frozenUnitPrice;

  /// Costo congelado en el momento de agregar al carrito (O8).
  final num? frozenUnitCost;

  final num discount;

  num get subtotal => (frozenUnitPrice - discount) * quantity;

  /// Convierte a [SaleLine] para persistir en pending-sales o sales.
  SaleLine toSaleLine() => SaleLine(
    productCode: productCode,
    quantity: quantity,
    unitPrice: frozenUnitPrice,
    unitCost: frozenUnitCost,
    discount: discount,
    subtotal: subtotal,
  );
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class SalesRepository {
  // --- Ventas ---

  Future<List<Sale>> listSales({bool confirmedOnly = false});

  Future<Sale?> getSale(SaleCode code);

  /// Crea una venta confirmada. Las líneas deben llevar precio/costo congelados
  /// (O8): el repositorio no consulta precios actuales.
  /// Lanza [SaleException.emptyLines] si no hay líneas.
  Future<Sale> createSale({
    required String branchCode,
    required String cashierCode,
    required List<CartLine> lines,
    required String paymentMethodCode,
    num globalDiscount = 0,
    String? terminalCode,
    String? customerName,
  });

  /// Cancela una venta. Solo ventas en estado `confirmada` pueden cancelarse.
  Future<Sale> cancelSale(SaleCode code, {String? reason});

  // --- Operaciones pendientes (carrito interrumpido) ---

  /// O2: retorna la operación pendiente activa de un terminal, o null.
  Future<PendingSaleOperation?> getPendingOperation(String terminalCode);

  /// Lista todas las operaciones pendientes recuperables.
  Future<List<PendingSaleOperation>> listPendingOperations({
    String? branchCode,
  });

  /// Persiste o actualiza el carrito interrumpido del terminal.
  /// Idempotente: si ya existe una operación para el terminal la reemplaza.
  Future<PendingSaleOperation> savePendingOperation({
    required String ownerCode,
    required String terminalCode,
    required String branchCode,
    required List<CartLine> lines,
    num globalDiscount = 0,
    String? paymentMethodCode,
    PendingSaleStage stage = PendingSaleStage.carrito,
  });

  /// Marca la operación pendiente como finalizada (venta completada).
  Future<PendingSaleOperation> finalizePendingOperation(String code);

  /// Cancela una operación pendiente (cliente abandona).
  Future<PendingSaleOperation> cancelPendingOperation(String code);

  // --- Devoluciones ---

  Future<List<ReturnResult>> listReturns({SaleCode? originalSaleCode});

  /// Registra una devolución parcial o total.
  /// Lanza [SaleException.invalidReturn] si la venta no está confirmada
  /// o si se intenta devolver más unidades de las vendidas.
  Future<ReturnResult> createReturn({
    required SaleCode originalSaleCode,
    required List<CartLine> lines,
    required String refundMethodCode,
    String? createdBy,
  });
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpSalesRepository implements SalesRepository {
  HttpSalesRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  // -------------------------------------------------------------------------
  // Ventas
  // -------------------------------------------------------------------------

  @override
  Future<List<Sale>> listSales({
    bool confirmedOnly = false,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get('/${ApiResources.sales}');
    final Iterable<Sale> sales = _asMapList(response.data).map(Sale.fromJson);
    return confirmedOnly
        ? sales.where((Sale s) => s.status == SaleStatus.confirmada).toList()
        : sales.toList();
  });

  @override
  Future<Sale?> getSale(SaleCode code) => _guard(() async {
    try {
      final Response<dynamic> response = await _api.get(
        '/${ApiResources.sales}/$code',
      );
      if (response.data == null) return null;
      return Sale.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<Sale> createSale({
    required String branchCode,
    required String cashierCode,
    required List<CartLine> lines,
    required String paymentMethodCode,
    num globalDiscount = 0,
    String? terminalCode,
    String? customerName,
  }) => _guard(() async {
    if (lines.isEmpty) {
      throw const SaleException(
        code: SaleErrorCode.emptyLines,
        message: 'No se puede crear una venta sin líneas.',
      );
    }

    final List<Map<String, dynamic>> saleLines = lines
        .map((CartLine l) => l.toSaleLine().toJson())
        .toList();

    final num total =
        lines.fold<num>(0, (num acc, CartLine l) => acc + l.subtotal) -
        globalDiscount;

    final String now = DateTime.now().toUtc().toIso8601String();

    final Response<dynamic> response = await _api.post(
      '/${ApiResources.sales}',
      data: <String, dynamic>{
        'branchCode': branchCode,
        'cashierCode': cashierCode,
        'terminalCode': terminalCode,
        'lines': saleLines,
        'globalDiscount': globalDiscount,
        'paymentMethodCode': paymentMethodCode,
        'customerName': customerName,
        'total': total,
        'status': 'confirmada',
        'confirmedAt': now,
        'createdAt': now,
      },
    );
    return Sale.fromJson(_asMap(response.data));
  });

  @override
  Future<Sale> cancelSale(SaleCode code, {String? reason}) => _guard(() async {
    final Sale? existing = await getSale(code);
    if (existing == null) {
      throw SaleException(
        code: SaleErrorCode.notFound,
        message: 'Venta $code no encontrada.',
      );
    }
    if (existing.status == SaleStatus.cancelada) {
      throw SaleException(
        code: SaleErrorCode.alreadyCancelled,
        message: 'La venta $code ya está cancelada.',
      );
    }
    if (existing.status == SaleStatus.devuelta) {
      throw SaleException(
        code: SaleErrorCode.alreadyReturned,
        message: 'La venta $code ya fue devuelta y no puede cancelarse.',
      );
    }

    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.sales}/$code',
      data: <String, dynamic>{
        'status': 'cancelada',
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
        'cancelReason': reason,
      },
    );
    return Sale.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Operaciones pendientes
  // -------------------------------------------------------------------------

  @override
  Future<PendingSaleOperation?> getPendingOperation(String terminalCode) =>
      _guard(() async {
        final List<PendingSaleOperation> all = await listPendingOperations();
        for (final PendingSaleOperation op in all) {
          if (op.terminalCode == terminalCode &&
              op.status == PendingSaleStatus.recuperable) {
            return op;
          }
        }
        return null;
      });

  @override
  Future<List<PendingSaleOperation>> listPendingOperations({
    String? branchCode,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.pendingSales}',
    );
    final Iterable<PendingSaleOperation> ops = _asMapList(response.data)
        .map(PendingSaleOperation.fromJson);
    return branchCode == null
        ? ops.toList()
        : ops
              .where((PendingSaleOperation o) => o.branchCode == branchCode)
              .toList();
  });

  @override
  Future<PendingSaleOperation> savePendingOperation({
    required String ownerCode,
    required String terminalCode,
    required String branchCode,
    required List<CartLine> lines,
    num globalDiscount = 0,
    String? paymentMethodCode,
    PendingSaleStage stage = PendingSaleStage.carrito,
  }) => _guard(() async {
    final List<Map<String, dynamic>> saleLines = lines
        .map((CartLine l) => l.toSaleLine().toJson())
        .toList();

    final num total =
        lines.fold<num>(0, (num acc, CartLine l) => acc + l.subtotal) -
        globalDiscount;

    final String now = DateTime.now().toUtc().toIso8601String();

    // Idempotencia: si ya existe una operación recuperable para el terminal,
    // actualizarla en lugar de crear una nueva (O2).
    final PendingSaleOperation? existing = await getPendingOperation(
      terminalCode,
    );

    if (existing != null) {
      final Response<dynamic> response = await _api.patch(
        '/${ApiResources.pendingSales}/${existing.code}',
        data: <String, dynamic>{
          'lines': saleLines,
          'globalDiscount': globalDiscount,
          'total': total,
          'paymentMethodCode': paymentMethodCode,
          'stage': _stageToWire(stage),
          'lastModifiedAt': now,
        },
      );
      return PendingSaleOperation.fromJson(_asMap(response.data));
    }

    final Response<dynamic> response = await _api.post(
      '/${ApiResources.pendingSales}',
      data: <String, dynamic>{
        'ownerCode': ownerCode,
        'terminalCode': terminalCode,
        'branchCode': branchCode,
        'lines': saleLines,
        'globalDiscount': globalDiscount,
        'total': total,
        'paymentMethodCode': paymentMethodCode,
        'stage': _stageToWire(stage),
        'status': 'recuperable',
        'lastModifiedAt': now,
      },
    );
    return PendingSaleOperation.fromJson(_asMap(response.data));
  });

  @override
  Future<PendingSaleOperation> finalizePendingOperation(String code) =>
      _guard(() async {
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.pendingSales}/$code',
          data: <String, dynamic>{
            'status': 'finalizada',
            'lastModifiedAt': DateTime.now().toUtc().toIso8601String(),
          },
        );
        return PendingSaleOperation.fromJson(_asMap(response.data));
      });

  @override
  Future<PendingSaleOperation> cancelPendingOperation(String code) =>
      _guard(() async {
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.pendingSales}/$code',
          data: <String, dynamic>{
            'status': 'cancelada',
            'lastModifiedAt': DateTime.now().toUtc().toIso8601String(),
          },
        );
        return PendingSaleOperation.fromJson(_asMap(response.data));
      });

  // -------------------------------------------------------------------------
  // Devoluciones
  // -------------------------------------------------------------------------

  @override
  Future<List<ReturnResult>> listReturns({SaleCode? originalSaleCode}) =>
      _guard(() async {
        final Response<dynamic> response = await _api.get(
          '/${ApiResources.returns}',
        );
        final Iterable<ReturnResult> returns = _asMapList(response.data)
            .map(ReturnResult.fromJson);
        return originalSaleCode == null
            ? returns.toList()
            : returns
                  .where(
                    (ReturnResult r) => r.originalSaleCode == originalSaleCode,
                  )
                  .toList();
      });

  @override
  Future<ReturnResult> createReturn({
    required SaleCode originalSaleCode,
    required List<CartLine> lines,
    required String refundMethodCode,
    String? createdBy,
  }) => _guard(() async {
    final Sale? original = await getSale(originalSaleCode);
    if (original == null) {
      throw SaleException(
        code: SaleErrorCode.notFound,
        message: 'Venta $originalSaleCode no encontrada.',
      );
    }
    if (original.status != SaleStatus.confirmada) {
      throw SaleException(
        code: SaleErrorCode.invalidReturn,
        message:
            'Solo se pueden devolver ventas confirmadas. '
            'Estado actual: ${original.status.name}.',
      );
    }

    // Validar que no se devuelvan más unidades de las vendidas.
    for (final CartLine returnLine in lines) {
      final SaleLine? originalLine = original.lines
          .where((SaleLine l) => l.productCode == returnLine.productCode)
          .firstOrNull;
      if (originalLine == null) {
        throw SaleException(
          code: SaleErrorCode.invalidReturn,
          message:
              'El producto ${returnLine.productCode} no existe en la venta original.',
        );
      }
      if (returnLine.quantity > originalLine.quantity) {
        throw SaleException(
          code: SaleErrorCode.invalidReturn,
          message:
              'No se pueden devolver ${returnLine.quantity} unidades de '
              '${returnLine.productCode}: solo se vendieron ${originalLine.quantity}.',
        );
      }
    }

    final num refundAmount = lines.fold<num>(
      0,
      (num acc, CartLine l) => acc + l.subtotal,
    );

    final String now = DateTime.now().toUtc().toIso8601String();

    final Response<dynamic> response = await _api.post(
      '/${ApiResources.returns}',
      data: <String, dynamic>{
        'originalSaleCode': originalSaleCode,
        'lines': lines.map((CartLine l) => l.toSaleLine().toJson()).toList(),
        'refundAmount': refundAmount,
        'refundMethodCode': refundMethodCode,
        'createdAt': now,
        'createdBy': createdBy,
      },
    );
    return ReturnResult.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  static String _stageToWire(PendingSaleStage stage) {
    switch (stage) {
      case PendingSaleStage.carrito:
        return 'carrito';
      case PendingSaleStage.preparandoPago:
        return 'preparando-pago';
      case PendingSaleStage.pagoEnProcesamiento:
        return 'pago-en-procesamiento';
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const SaleException(
      code: SaleErrorCode.server,
      message: 'Respuesta de venta inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const SaleException(
      code: SaleErrorCode.server,
      message: 'Lista de ventas inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SaleException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw SaleException(
        code: SaleErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  SaleException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error en repositorio de ventas');

    if (status == 404) {
      return SaleException(
        code: SaleErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return SaleException(
        code: SaleErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return SaleException(
        code: SaleErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return SaleException(
      code: SaleErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
