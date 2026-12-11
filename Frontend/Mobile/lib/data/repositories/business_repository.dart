// Ticket FL-F1-08 — Repositorio de negocio y configuración.
// Refs: Docs/01-Specs/Specs_v2.3.md §1.6, §13.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/catalog.dart';
import '../../domain/usecases/business_mode.dart' as mode_policy;
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum BusinessErrorCode {
  notFound,
  cannotArchiveImplicitBranch,
  invalidModeTransition,
  invalidReceiptFormat,
  network,
  server,
  unknown,
}

class BusinessException implements Exception {
  const BusinessException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final BusinessErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'BusinessException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class BusinessRepository {
  Future<Business> getBusiness();

  Future<Business> updateBusiness(Map<String, dynamic> changes);

  /// T13/E20: los flags de modo son persistentes y no se revierten automáticamente.
  Future<Business> updateModeFlags(BusinessModeFlags flags);

  Future<List<Branch>> listBranches({bool activeOnly = false});

  Future<Branch?> getBranch(BranchCode code);

  /// §1.6: todo negocio cuenta con su sucursal implícita (`SUC-001`).
  Future<Branch> getImplicitBranch();

  Future<Branch> createBranch({
    required String name,
    String? address,
    String? phone,
  });

  Future<Branch> updateBranch(BranchCode code, Map<String, dynamic> changes);

  /// E20: archivar sucursales no revierte `sucursalesMultiples`.
  Future<Branch> archiveBranch(BranchCode code);

  Future<List<PaymentMethod>> listPaymentMethods({bool activeOnly = false});

  Future<PaymentMethod> updatePaymentMethod(
    String code, {
    bool? globalEnabled,
    bool? activo,
    String? name,
  });

  Future<BusinessSettings> getSettings();

  /// B1/T40: ticket térmico de 80 mm por defecto.
  Future<ReceiptConfig> getReceiptConfig();

  Future<ReceiptConfig> updateReceiptConfig(ReceiptConfig receipt);

  Future<BusinessSettings> updateSettings(Map<String, dynamic> changes);
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpBusinessRepository implements BusinessRepository {
  HttpBusinessRepository({required ApiClient apiClient}) : _api = apiClient;

  static const Set<String> _validReceiptFormats = <String>{
    ReceiptFormats.thermal80,
    ReceiptFormats.thermal58,
    ReceiptFormats.a4,
  };

  final ApiClient _api;

  @override
  Future<Business> getBusiness() => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.business}',
    );
    final List<Map<String, dynamic>> items = _asMapList(response.data);
    if (items.isEmpty) {
      throw const BusinessException(
        code: BusinessErrorCode.notFound,
        message: 'No existe configuración de negocio registrada.',
      );
    }
    return Business.fromJson(items.first);
  });

  @override
  Future<Business> updateBusiness(Map<String, dynamic> changes) =>
      _guard(() async {
        final Business current = await getBusiness();
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.business}/${current.code}',
          data: changes,
        );
        return Business.fromJson(_asMap(response.data));
      });

  @override
  Future<Business> updateModeFlags(BusinessModeFlags flags) => _guard(() async {
    final List<Branch> activeBranches = await listBranches(activeOnly: true);
    if (!flags.sucursalesMultiples && activeBranches.length >= 2) {
      throw const BusinessException(
        code: BusinessErrorCode.invalidModeTransition,
        message: 'No se puede desactivar sucursales múltiples con 2 o más sucursales activas.',
      );
    }
    return updateBusiness(<String, dynamic>{'flags': flags.toJson()});
  });

  @override
  Future<List<Branch>> listBranches({bool activeOnly = false}) =>
      _guard(() async {
        final Response<dynamic> response = await _api.get(
          '/${ApiResources.branches}',
        );
        final Iterable<Branch> branches = _asMapList(response.data)
            .map(Branch.fromJson);
        return activeOnly
            ? branches.where((Branch b) => b.activo).toList()
            : branches.toList();
      });

  @override
  Future<Branch?> getBranch(BranchCode code) => _guard(() async {
    try {
      final Response<dynamic> response = await _api.get(
        '/${ApiResources.branches}/$code',
      );
      if (response.data == null) return null;
      return Branch.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  });

  @override
  Future<Branch> getImplicitBranch() => _guard(() async {
    final Business business = await getBusiness();
    final List<Branch> branches = await listBranches();
    for (final Branch branch in branches) {
      if (branch.isImplicit || branch.code == business.implicitBranchCode) {
        return branch;
      }
    }
    throw BusinessException(
      code: BusinessErrorCode.notFound,
      message:
          'Sucursal implícita ${business.implicitBranchCode} no encontrada.',
    );
  });

  @override
  Future<Branch> createBranch({
    required String name,
    String? address,
    String? phone,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.post(
      '/${ApiResources.branches}',
      data: <String, dynamic>{
        'name': name.trim(),
        'address': address,
        'phone': phone,
        'isImplicit': false,
        'disabledPaymentMethods': <String>[],
        'priceOverrides': <String, num>{},
        'activo': true,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
    final Branch created = Branch.fromJson(_asMap(response.data));

    // §1.6: crear la segunda sucursal activa `sucursalesMultiples`
    // a través de la regla FL-F5-01 (sin reversión al archivar, E20).
    final Business business = await getBusiness();
    final List<Branch> activeBranches = await listBranches(activeOnly: true);
    final policyFlags =
        mode_policy.BusinessModeFlags.fromCatalog(business.flags);
    final updated = mode_policy.BusinessModeFlags.onBranchCreated(
      policyFlags,
      activeBranches.length,
    );
    if (updated.multipleBranches != policyFlags.multipleBranches) {
      await updateBusiness(<String, dynamic>{
        'flags': updated.toCatalog().toJson(),
      });
    }

    return created;
  });

  @override
  Future<Branch> updateBranch(BranchCode code, Map<String, dynamic> changes) =>
      _guard(() async {
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.branches}/$code',
          data: changes,
        );
        return Branch.fromJson(_asMap(response.data));
      });

  @override
  Future<Branch> archiveBranch(BranchCode code) => _guard(() async {
    final Branch? existing = await getBranch(code);
    if (existing == null) {
      throw BusinessException(
        code: BusinessErrorCode.notFound,
        message: 'Sucursal $code no encontrada.',
      );
    }
    if (existing.isImplicit) {
      throw const BusinessException(
        code: BusinessErrorCode.cannotArchiveImplicitBranch,
        message: 'La sucursal implícita no se puede archivar.',
      );
    }
    // E20: archivar hasta quedar una activa mantiene `sucursalesMultiples`.
    return updateBranch(code, <String, dynamic>{'activo': false});
  });

  @override
  Future<List<PaymentMethod>> listPaymentMethods({bool activeOnly = false}) =>
      _guard(() async {
        final Response<dynamic> response = await _api.get(
          '/${ApiResources.paymentMethods}',
        );
        final Iterable<PaymentMethod> methods = _asMapList(response.data)
            .map(PaymentMethod.fromJson);
        return activeOnly
            ? methods.where((PaymentMethod m) => m.activo).toList()
            : methods.toList();
      });

  @override
  Future<PaymentMethod> updatePaymentMethod(
    String code, {
    bool? globalEnabled,
    bool? activo,
    String? name,
  }) => _guard(() async {
    final Map<String, dynamic> changes = <String, dynamic>{
      'globalEnabled': ?globalEnabled,
      'activo': ?activo,
      if (name != null) 'name': name.trim(),
    };
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.paymentMethods}/$code',
      data: changes,
    );
    return PaymentMethod.fromJson(_asMap(response.data));
  });

  @override
  Future<BusinessSettings> getSettings() => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.settings}',
    );
    final List<Map<String, dynamic>> items = _asMapList(response.data);
    if (items.isEmpty) {
      throw const BusinessException(
        code: BusinessErrorCode.notFound,
        message: 'Configuración general no encontrada.',
      );
    }
    final Map<String, dynamic> raw = items.first;
    final Map<String, dynamic> rawReceipt =
        (raw['receipt'] as Map?)?.cast<String, dynamic>() ??
        <String, dynamic>{};
    final String? format = rawReceipt['format'] as String?;
    if (format == null || format.isEmpty) {
      raw['receipt'] = <String, dynamic>{
        ...rawReceipt,
        'format': ReceiptFormats.thermal80,
      };
    }
    return BusinessSettings.fromJson(raw);
  });

  @override
  Future<ReceiptConfig> getReceiptConfig() async {
    final BusinessSettings settings = await getSettings();
    return settings.receipt;
  }

  @override
  Future<ReceiptConfig> updateReceiptConfig(ReceiptConfig receipt) =>
      _guard(() async {
        if (!_validReceiptFormats.contains(receipt.format)) {
          throw BusinessException(
            code: BusinessErrorCode.invalidReceiptFormat,
            message: 'Formato de comprobante inválido: ${receipt.format}',
          );
        }
        final BusinessSettings updated = await updateSettings(<String, dynamic>{
          'receipt': receipt.toJson(),
        });
        return updated.receipt;
      });

  @override
  Future<BusinessSettings> updateSettings(Map<String, dynamic> changes) =>
      _guard(() async {
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.settings}',
          data: changes,
        );
        return BusinessSettings.fromJson(_asMap(response.data));
      });

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) {
      return data.cast<String, dynamic>();
    }
    throw const BusinessException(
      code: BusinessErrorCode.server,
      message: 'Respuesta de negocio inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const BusinessException(
      code: BusinessErrorCode.server,
      message: 'Lista de negocio inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on BusinessException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw BusinessException(
        code: BusinessErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  BusinessException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error de configuración de negocio');

    if (status == 404) {
      return BusinessException(
        code: BusinessErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return BusinessException(
        code: BusinessErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return BusinessException(
        code: BusinessErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return BusinessException(
      code: BusinessErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
