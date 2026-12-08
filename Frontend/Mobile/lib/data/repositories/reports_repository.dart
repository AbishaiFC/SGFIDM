// Ticket FL-F1-14 — Repositorio de reportes y exportaciones.
// Refs: Docs/01-Specs/Specs_v2.3.md §12.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/engagement.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum ReportErrorCode {
  notFound,
  exportLimitExceeded,
  exportPermissionRequired,
  network,
  server,
  unknown,
}

class ReportException implements Exception {
  const ReportException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final ReportErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'ReportException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class ReportsRepository {
  // --- Definiciones de reportes (solo lectura, §12.2) ---

  Future<List<ReportDefinition>> listReportDefinitions();

  Future<ReportDefinition?> getReportDefinition(ReportKey code);

  // --- Exportaciones ---

  /// Lista el historial de exportaciones.
  /// Los metadatos se retienen 90 días (§12.2); los archivos NO se almacenan.
  Future<List<ExportRecord>> listExports({
    ReportKey? reportCode,
    bool activeOnly = false,
  });

  Future<ExportRecord?> getExport(ExportCode code);

  /// Registra una nueva exportación.
  ///
  /// Reglas (§12.2):
  /// - [request.exceedsMaxRows] → lanza [ReportException.exportLimitExceeded].
  /// - [hasExportPermission] false → lanza [ReportException.exportPermissionRequired].
  /// - Metadatos retenidos 90 días; archivo NO almacenado.
  Future<ExportRecord> requestExport({
    required ExportRequest request,
    required bool hasExportPermission,
    String? requestedBy,
  });

  /// Marca un registro de exportación como descartado (retención reducida).
  Future<ExportRecord> discardExport(ExportCode code);

  // --- Encabezado contextual (§12.2) ---

  /// Construye el encabezado contextual obligatorio para un reporte.
  ReportContextHeader buildContextHeader({
    required String period,
    required List<String> branches,
    required String userCode,
    required String currency,
    List<ReportFilterEntry> filters = const <ReportFilterEntry>[],
  });
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpReportsRepository implements ReportsRepository {
  HttpReportsRepository({required ApiClient apiClient}) : _api = apiClient;

  static const int _maxRows = ExportRequest.defaultMaxRows; // 50 000
  static const int _retentionDays = ExportRecord.retentionDays; // 90

  final ApiClient _api;

  // -------------------------------------------------------------------------
  // Definiciones de reportes — solo lectura (§12.2)
  // -------------------------------------------------------------------------

  @override
  Future<List<ReportDefinition>> listReportDefinitions() =>
      _guard(() async {
        final Response<dynamic> response = await _api.get(
          '/${ApiResources.reportDefinitions}',
        );
        return _asMapList(response.data)
            .map(ReportDefinition.fromJson)
            .toList();
      });

  @override
  Future<ReportDefinition?> getReportDefinition(ReportKey code) =>
      _guard(() async {
        final String wireCode = _reportKeyToWire(code);
        try {
          final Response<dynamic> response = await _api.get(
            '/${ApiResources.reportDefinitions}/$wireCode',
          );
          if (response.data == null) return null;
          return ReportDefinition.fromJson(_asMap(response.data));
        } on DioException catch (e) {
          if (e.response?.statusCode == 404) return null;
          rethrow;
        }
      });

  // -------------------------------------------------------------------------
  // Exportaciones
  // -------------------------------------------------------------------------

  @override
  Future<List<ExportRecord>> listExports({
    ReportKey? reportCode,
    bool activeOnly = false,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.exports}',
    );
    Iterable<ExportRecord> records =
        _asMapList(response.data).map(ExportRecord.fromJson);

    if (reportCode != null) {
      records = records.where(
        (ExportRecord r) => r.reportCode == reportCode,
      );
    }
    if (activeOnly) {
      records = records.where(
        (ExportRecord r) => r.status != ExportStatus.descartada,
      );
    }
    return records.toList();
  });

  @override
  Future<ExportRecord?> getExport(ExportCode code) => _guard(() async {
    try {
      final Response<dynamic> response = await _api.get(
        '/${ApiResources.exports}/$code',
      );
      if (response.data == null) return null;
      return ExportRecord.fromJson(_asMap(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<ExportRecord> requestExport({
    required ExportRequest request,
    required bool hasExportPermission,
    String? requestedBy,
  }) => _guard(() async {
    // §12.2: `report.export` requerido.
    if (!hasExportPermission) {
      throw const ReportException(
        code: ReportErrorCode.exportPermissionRequired,
        message:
            'Se requiere el permiso report.export para exportar datos.',
      );
    }

    // §12.2: límite de 50,000 filas.
    if (request.exceedsMaxRows) {
      throw ReportException(
        code: ReportErrorCode.exportLimitExceeded,
        message:
            'La exportación supera el límite de $_maxRows filas '
            '(solicitadas: ${request.rowCount}).',
      );
    }

    final String now = DateTime.now().toUtc().toIso8601String();
    // Metadatos retenidos 90 días (§12.2).
    final String expiresAt = DateTime.now()
        .toUtc()
        .add(const Duration(days: _retentionDays))
        .toIso8601String();

    final String wireFormat =
        request.format == ExportFormat.csv ? 'csv' : 'xlsx';
    final String wireReportCode = _reportKeyToWire(request.reportCode);

    final Response<dynamic> response = await _api.post(
      '/${ApiResources.exports}',
      data: <String, dynamic>{
        'reportCode': wireReportCode,
        'format': wireFormat,
        'description': _buildDescription(request),
        'rowCount': request.rowCount,
        'status': 'generada',
        'expiresAt': expiresAt,
        'createdAt': now,
        'createdBy': requestedBy,
        // El archivo en sí NO se almacena; solo los metadatos (§12.2).
        'header': request.header.toJson(),
        'separator': request.separator,
        'includeTotals': request.includeTotals,
      },
    );
    return ExportRecord.fromJson(_asMap(response.data));
  });

  @override
  Future<ExportRecord> discardExport(ExportCode code) => _guard(() async {
    final ExportRecord? existing = await getExport(code);
    if (existing == null) {
      throw ReportException(
        code: ReportErrorCode.notFound,
        message: 'Exportación $code no encontrada.',
      );
    }
    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.exports}/$code',
      data: <String, dynamic>{
        'status': 'descartada',
        'updatedAt': now,
      },
    );
    return ExportRecord.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Encabezado contextual (§12.2)
  // -------------------------------------------------------------------------

  @override
  ReportContextHeader buildContextHeader({
    required String period,
    required List<String> branches,
    required String userCode,
    required String currency,
    List<ReportFilterEntry> filters = const <ReportFilterEntry>[],
  }) => ReportContextHeader(
    period: period,
    branches: branches,
    filters: filters,
    generatedAt: DateTime.now().toUtc().toIso8601String(),
    userCode: userCode,
    currency: currency,
  );

  // -------------------------------------------------------------------------
  // Helpers privados
  // -------------------------------------------------------------------------

  static String _reportKeyToWire(ReportKey key) {
    switch (key) {
      case ReportKey.rep02:
        return 'rep-02';
      case ReportKey.rep03:
        return 'rep-03';
      case ReportKey.rep04:
        return 'rep-04';
      case ReportKey.rep05:
        return 'rep-05';
    }
  }

  /// Genera una descripción legible a partir de la solicitud de exportación.
  static String _buildDescription(ExportRequest request) {
    final String reportLabel = switch (request.reportCode) {
      ReportKey.rep02 => 'Ventas',
      ReportKey.rep03 => 'Inventario',
      ReportKey.rep04 => 'Caja',
      ReportKey.rep05 => 'Finanzas',
    };
    final String fmt =
        request.format == ExportFormat.csv ? 'CSV' : 'XLSX';
    return '$reportLabel · $fmt · ${request.header.period}';
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const ReportException(
      code: ReportErrorCode.server,
      message: 'Respuesta de reportes inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const ReportException(
      code: ReportErrorCode.server,
      message: 'Lista de reportes inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ReportException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw ReportException(
        code: ReportErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  ReportException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error en repositorio de reportes');

    if (status == 404) {
      return ReportException(
        code: ReportErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return ReportException(
        code: ReportErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ReportException(
        code: ReportErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return ReportException(
      code: ReportErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
