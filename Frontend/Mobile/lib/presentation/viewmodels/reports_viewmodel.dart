// Ticket FL-F1-23 — ViewModel de reportes.
// Refs: Docs/01-Specs/Specs_v2.3.md §12.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:sgfidm_mobile/data/repositories/reports_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/usecases/export_policy.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class ReportsViewModel {
  ReportsViewModel(this._reportsRepository, this._session,
      {this._exportPolicy = const ExportPolicy()});

  final ReportsRepository _reportsRepository;
  final SessionViewModel _session;
  final ExportPolicy _exportPolicy;

  List<ReportDefinition> _definitions = const [];
  List<ExportRecord> _exports = const [];

  String? _period;
  List<String> _branches = const [];
  List<ReportFilterEntry> _filters = const <ReportFilterEntry>[];
  ExportFormat? _format;
  String? _separator;
  bool _includeTotals = false;
  int _rowCount = 0;

  List<ReportDefinition> get definitions => _definitions;

  List<ExportRecord> get exports => _exports;

  bool get canExport => _session.can(PermissionKeys.reportExport);

  String? get activeBranch => _session.activeBranch;

  /// Construye el encabezado contextual obligatorio para un reporte (T20).
  /// Requiere sucursal activa.
  ReportContextHeader buildContextHeader({
    required String period,
    required List<String> branches,
    required String currency,
    List<ReportFilterEntry> filters = const <ReportFilterEntry>[],
  }) {
    final user = _session;
    if (user.activeBranch == null) {
      throw const ReportException(
        code: ReportErrorCode.network,
        message: 'No hay sucursal activa.',
      );
    }

    return _reportsRepository.buildContextHeader(
      period: period,
      branches: branches,
      userCode: user.activeBranch!,
      currency: currency,
      filters: filters,
    );
  }

  /// Carga el catálogo de definiciones de reportes (solo lectura, T19).
  Future<void> loadDefinitions() async {
    _definitions = await _reportsRepository.listReportDefinitions();
  }

  /// Carga el historial de exportaciones.
  Future<void> loadExports({ReportKey? reportCode, bool activeOnly = false}) async {
    _exports = await _reportsRepository.listExports(
      reportCode: reportCode,
      activeOnly: activeOnly,
    );
  }

  /// Obtiene una definición de reporte por código.
  Future<ReportDefinition?> getReportDefinition(ReportKey code) async {
    return _reportsRepository.getReportDefinition(code);
  }

  /// Obtiene un registro de exportación por código.
  Future<ExportRecord?> getExport(ExportCode code) async {
    return _reportsRepository.getExport(code);
  }

  // --- Configuración de solicitud de exportación ---

  void setPeriod(String? period) => _period = period;

  void setBranches(List<String> branches) => _branches = List.unmodifiable(branches);

  void setFilters(List<ReportFilterEntry> filters) =>
      _filters = List.unmodifiable(filters);

  void setFormat(ExportFormat? format) => _format = format;

  void setSeparator(String? separator) => _separator = separator;

  void setIncludeTotals(bool includeTotals) => _includeTotals = includeTotals;

  void setRowCount(int rowCount) => _rowCount = rowCount;

  /// Solicita una exportación (G11: exige permiso report.export).
  /// Lanza [ReportException.exportPermissionRequired] si no tiene el permiso.
  /// Lanza [ReportException.exportLimitExceeded] si supera el límite de filas.
  Future<ExportRecord> requestExport({
    required ReportKey reportCode,
    required ExportFormat format,
    required String period,
    required String currency,
    List<String> branches = const <String>[],
    List<ReportFilterEntry> filters = const <ReportFilterEntry>[],
    String separator = ',',
    bool includeTotals = false,
    int rowCount = 0,
    String? requestedBy,
  }) async {
    if (!canExport) {
      throw const ReportException(
        code: ReportErrorCode.exportPermissionRequired,
        message:
            'Se requiere el permiso report.export para exportar datos.',
      );
    }
    if (_exportPolicy.exceedsLimit(rowCount)) {
      throw ReportException(
        code: ReportErrorCode.exportLimitExceeded,
        message: 'La exportación supera el límite de '
            '${_exportPolicy.maxRows()} filas (solicitadas: $rowCount).',
      );
    }

    final header = _reportsRepository.buildContextHeader(
      period: period,
      branches: branches,
      userCode: _session.activeBranch ?? '',
      currency: currency,
      filters: filters,
    );

    final request = ExportRequest(
      reportCode: reportCode,
      format: format,
      separator: separator,
      includeTotals: includeTotals,
      header: header,
      rowCount: rowCount,
    );

    return _reportsRepository.requestExport(
      request: request,
      hasExportPermission: canExport,
      requestedBy: requestedBy,
    );
  }

  /// Marca un registro de exportación como descartado (retención reducida).
  Future<ExportRecord> discardExport(ExportCode code) async {
    return _reportsRepository.discardExport(code);
  }

  void dispose() {
    _definitions = const [];
    _exports = const [];
    _period = null;
    _branches = const [];
    _filters = const <ReportFilterEntry>[];
    _format = null;
    _separator = null;
    _includeTotals = false;
    _rowCount = 0;
  }
}
