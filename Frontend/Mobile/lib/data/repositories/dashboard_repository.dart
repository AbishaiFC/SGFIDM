// Ticket FL-F1-13 — Repositorio del dashboard.
// Refs: Docs/01-Specs/Specs_v2.3.md §3.5-3.9;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/engagement.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum DashboardErrorCode {
  notFound,
  cannotDeleteCriticalWidget,
  network,
  server,
  unknown,
}

class DashboardException implements Exception {
  const DashboardException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final DashboardErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'DashboardException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class DashboardRepository {
  // --- Indicadores ---

  /// Devuelve los indicadores del dashboard para [range] (RF6: Hoy por defecto).
  Future<List<DashboardIndicator>> getIndicators({
    DateRangeKey range = DateRangeKey.hoy,
  });

  // --- Alertas ---

  Future<List<DashboardAlert>> getAlerts();

  // --- Catálogo de widgets ---

  /// Devuelve todos los widgets definidos en el sistema.
  Future<List<WidgetDefinition>> listWidgetDefinitions();

  /// Devuelve los widgets cuyo preset incluye el modo de negocio indicado (W9).
  Future<List<WidgetDefinition>> getWidgetsByPreset(BusinessPreset preset);

  // --- Preferencias de widgets por cuenta ---

  /// W4/W8: preferencias persistidas por cuenta, no por dispositivo.
  /// Devuelve null si la cuenta aún no ha personalizado su dashboard.
  Future<WidgetPreference?> getPreferences(String accountCode);

  /// Inicializa preferencias con el preset del modo de negocio (W9, W5).
  /// Rango por defecto: Hoy (RF6).
  Future<WidgetPreference> initPreferencesFromPreset({
    required String accountCode,
    required BusinessPreset preset,
  });

  /// Actualiza el orden de los widgets de la cuenta.
  Future<WidgetPreference> reorderWidgets({
    required String accountCode,
    required List<WidgetKey> order,
  });

  /// Oculta un widget. Los widgets críticos solo pueden ocultarse, no
  /// eliminarse (W7): si se intenta eliminar uno crítico, se oculta.
  Future<WidgetPreference> hideWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  });

  /// Restaura un widget oculto o eliminado a la vista.
  Future<WidgetPreference> restoreWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  });

  /// Elimina un widget opcional. Si el widget es crítico, en lugar de
  /// lanzar error lo oculta (W7: la acción se convierte en ocultamiento).
  Future<WidgetPreference> deleteWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  });

  /// Restablece la disposición al preset por defecto del modo de negocio (W5).
  Future<WidgetPreference> resetToPreset({
    required String accountCode,
    required BusinessPreset preset,
  });
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpDashboardRepository implements DashboardRepository {
  HttpDashboardRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  // -------------------------------------------------------------------------
  // Indicadores
  // -------------------------------------------------------------------------

  @override
  Future<List<DashboardIndicator>> getIndicators({
    DateRangeKey range = DateRangeKey.hoy,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.dashboardIndicators}',
    );
    final String wireRange = _rangeToWire(range);
    return _asMapList(response.data)
        .map(DashboardIndicator.fromJson)
        .where(
          (DashboardIndicator i) =>
              i.range == range ||
              // Si la semilla no tiene el rango solicitado, devuelve lo disponible.
              _rangeToWire(i.range) == wireRange,
        )
        .toList();
  });

  // -------------------------------------------------------------------------
  // Alertas
  // -------------------------------------------------------------------------

  @override
  Future<List<DashboardAlert>> getAlerts() => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.dashboardAlerts}',
    );
    return _asMapList(response.data).map(DashboardAlert.fromJson).toList();
  });

  // -------------------------------------------------------------------------
  // Catálogo de widgets
  // -------------------------------------------------------------------------

  @override
  Future<List<WidgetDefinition>> listWidgetDefinitions() => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.widgets}',
    );
    return _asMapList(response.data).map(WidgetDefinition.fromJson).toList();
  });

  @override
  Future<List<WidgetDefinition>> getWidgetsByPreset(BusinessPreset preset) =>
      _guard(() async {
        final List<WidgetDefinition> all = await listWidgetDefinitions();
        return all
            .where((WidgetDefinition w) => w.presets.contains(preset))
            .toList();
      });

  // -------------------------------------------------------------------------
  // Preferencias por cuenta
  // -------------------------------------------------------------------------

  @override
  Future<WidgetPreference?> getPreferences(String accountCode) =>
      _guard(() async {
        try {
          final Response<dynamic> response = await _api.get(
            '/${ApiResources.widgetPreferences}/$accountCode',
          );
          if (response.data == null) return null;
          return WidgetPreference.fromJson(_asMap(response.data));
        } on DioException catch (e) {
          if (e.response?.statusCode == 404) return null;
          rethrow;
        }
      });

  @override
  Future<WidgetPreference> initPreferencesFromPreset({
    required String accountCode,
    required BusinessPreset preset,
  }) => _guard(() async {
    // W9: el orden inicial viene del preset del modo de negocio.
    final List<WidgetDefinition> presetWidgets = await getWidgetsByPreset(
      preset,
    );
    final List<WidgetKey> initialOrder = presetWidgets
        .map((WidgetDefinition w) => w.key)
        .toList();

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.post(
      '/${ApiResources.widgetPreferences}',
      data: <String, dynamic>{
        'code': accountCode, // mock store lookup key
        'accountCode': accountCode,
        'order': initialOrder.map(_keyToWire).toList(),
        'hidden': <String>[],
        'deleted': <String>[],
        'updatedAt': now,
      },
    );
    return WidgetPreference.fromJson(_asMap(response.data));
  });

  @override
  Future<WidgetPreference> reorderWidgets({
    required String accountCode,
    required List<WidgetKey> order,
  }) => _guard(() async {
    final WidgetPreference current = await _requirePreferences(accountCode);
    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.widgetPreferences}/$accountCode',
      data: <String, dynamic>{
        'order': order.map(_keyToWire).toList(),
        'hidden': current.hidden.map(_keyToWire).toList(),
        'deleted': current.deleted.map(_keyToWire).toList(),
        'updatedAt': now,
      },
    );
    return WidgetPreference.fromJson(_asMap(response.data));
  });

  @override
  Future<WidgetPreference> hideWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  }) => _guard(() async {
    final WidgetPreference current = await _requirePreferences(accountCode);

    // Evitar duplicados.
    if (current.hidden.contains(widgetKey)) return current;

    final List<WidgetKey> newHidden = <WidgetKey>[...current.hidden, widgetKey];
    // Quitar de order si estaba ahí.
    final List<WidgetKey> newOrder = current.order
        .where((WidgetKey k) => k != widgetKey)
        .toList();

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.widgetPreferences}/$accountCode',
      data: <String, dynamic>{
        'order': newOrder.map(_keyToWire).toList(),
        'hidden': newHidden.map(_keyToWire).toList(),
        'deleted': current.deleted.map(_keyToWire).toList(),
        'updatedAt': now,
      },
    );
    return WidgetPreference.fromJson(_asMap(response.data));
  });

  @override
  Future<WidgetPreference> restoreWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  }) => _guard(() async {
    final WidgetPreference current = await _requirePreferences(accountCode);

    final List<WidgetKey> newHidden = current.hidden
        .where((WidgetKey k) => k != widgetKey)
        .toList();
    final List<WidgetKey> newDeleted = current.deleted
        .where((WidgetKey k) => k != widgetKey)
        .toList();

    // Restaurar al final del orden si no estaba ya.
    final List<WidgetKey> newOrder = current.order.contains(widgetKey)
        ? current.order
        : <WidgetKey>[...current.order, widgetKey];

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.widgetPreferences}/$accountCode',
      data: <String, dynamic>{
        'order': newOrder.map(_keyToWire).toList(),
        'hidden': newHidden.map(_keyToWire).toList(),
        'deleted': newDeleted.map(_keyToWire).toList(),
        'updatedAt': now,
      },
    );
    return WidgetPreference.fromJson(_asMap(response.data));
  });

  @override
  Future<WidgetPreference> deleteWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  }) => _guard(() async {
    // W7: si el widget es crítico, convertir la acción en ocultamiento.
    final List<WidgetDefinition> all = await listWidgetDefinitions();
    final WidgetDefinition? def = all
        .where((WidgetDefinition w) => w.key == widgetKey)
        .firstOrNull;

    if (def != null && def.kind == WidgetKind.critical) {
      // Crítico → ocultar en lugar de eliminar (W7).
      return hideWidget(accountCode: accountCode, widgetKey: widgetKey);
    }

    final WidgetPreference current = await _requirePreferences(accountCode);

    // Evitar duplicados.
    if (current.deleted.contains(widgetKey)) return current;

    final List<WidgetKey> newDeleted = <WidgetKey>[
      ...current.deleted,
      widgetKey,
    ];
    final List<WidgetKey> newOrder = current.order
        .where((WidgetKey k) => k != widgetKey)
        .toList();
    final List<WidgetKey> newHidden = current.hidden
        .where((WidgetKey k) => k != widgetKey)
        .toList();

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.widgetPreferences}/$accountCode',
      data: <String, dynamic>{
        'order': newOrder.map(_keyToWire).toList(),
        'hidden': newHidden.map(_keyToWire).toList(),
        'deleted': newDeleted.map(_keyToWire).toList(),
        'updatedAt': now,
      },
    );
    return WidgetPreference.fromJson(_asMap(response.data));
  });

  @override
  Future<WidgetPreference> resetToPreset({
    required String accountCode,
    required BusinessPreset preset,
  }) => _guard(() async {
    // W5: vuelve a la disposición inicial del preset.
    final List<WidgetDefinition> presetWidgets = await getWidgetsByPreset(
      preset,
    );
    final List<WidgetKey> initialOrder = presetWidgets
        .map((WidgetDefinition w) => w.key)
        .toList();

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.widgetPreferences}/$accountCode',
      data: <String, dynamic>{
        'order': initialOrder.map(_keyToWire).toList(),
        'hidden': <String>[],
        'deleted': <String>[],
        'updatedAt': now,
      },
    );
    return WidgetPreference.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Helpers privados
  // -------------------------------------------------------------------------

  Future<WidgetPreference> _requirePreferences(String accountCode) async {
    final WidgetPreference? prefs = await getPreferences(accountCode);
    if (prefs == null) {
      throw DashboardException(
        code: DashboardErrorCode.notFound,
        message: 'No se encontraron preferencias para la cuenta $accountCode.',
      );
    }
    return prefs;
  }

  static String _rangeToWire(DateRangeKey range) {
    switch (range) {
      case DateRangeKey.hoy:
        return 'hoy';
      case DateRangeKey.semana:
        return 'semana';
      case DateRangeKey.mes:
        return 'mes';
    }
  }

  static String _keyToWire(WidgetKey key) {
    switch (key) {
      case WidgetKey.cashStatus:
        return 'cash-status';
      case WidgetKey.requiresAttention:
        return 'requires-attention';
      case WidgetKey.salesToday:
        return 'sales-today';
      case WidgetKey.branchComparison:
        return 'branch-comparison';
      case WidgetKey.topProducts:
        return 'top-products';
      case WidgetKey.quickActions:
        return 'quick-actions';
      case WidgetKey.lowStock:
        return 'low-stock';
      case WidgetKey.outOfStock:
        return 'out-of-stock';
      case WidgetKey.pendingTransfers:
        return 'pending-transfers';
      case WidgetKey.employeeActivity:
        return 'employee-activity';
      case WidgetKey.shiftSales:
        return 'shift-sales';
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const DashboardException(
      code: DashboardErrorCode.server,
      message: 'Respuesta de dashboard inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const DashboardException(
      code: DashboardErrorCode.server,
      message: 'Lista de dashboard inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DashboardException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw DashboardException(
        code: DashboardErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  DashboardException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error en repositorio de dashboard');

    if (status == 404) {
      return DashboardException(
        code: DashboardErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return DashboardException(
        code: DashboardErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return DashboardException(
        code: DashboardErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return DashboardException(
      code: DashboardErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
