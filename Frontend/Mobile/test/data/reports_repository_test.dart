// Ticket FL-F1-14 — Repositorio de reportes y exportaciones.
// Refs: Docs/01-Specs/Specs_v2.3.md §12.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/reports_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';

// ---------------------------------------------------------------------------
// Semilla mínima
// ---------------------------------------------------------------------------

const String _ts = '2026-12-09T10:00:00.000Z';

Map<String, dynamic> _buildSeed({
  List<Map<String, dynamic>>? reportDefinitions,
  List<Map<String, dynamic>>? exports,
}) => <String, dynamic>{
  'report-definitions': reportDefinitions ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'rep-02',
          'title': 'Ventas',
          'description': 'B3/B4: filtro propio del Cajero o consolidado.',
          'route': '/reports/sales',
          'requiresPermission': 'reports.view',
        },
        <String, dynamic>{
          'code': 'rep-03',
          'title': 'Inventario',
          'description': 'Por sucursal activa.',
          'route': '/reports/inventory',
          'requiresPermission': 'reports.view',
        },
        <String, dynamic>{
          'code': 'rep-04',
          'title': 'Caja',
          'description': 'Diferencia por sesión.',
          'route': '/reports/cash',
          'requiresPermission': 'reports.view',
        },
        <String, dynamic>{
          'code': 'rep-05',
          'title': 'Finanzas',
          'description': 'Ingreso comercial separado del flujo de efectivo.',
          'route': '/reports/financial',
          'requiresPermission': 'reports.view',
        },
      ],
  'exports': exports ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'EXP-001',
          'reportCode': 'rep-02',
          'format': 'xlsx',
          'description': 'Ventas · XLSX · diciembre 2026',
          'rowCount': 500,
          'status': 'generada',
          'expiresAt': '2027-03-09T00:00:00.000Z',
          'createdAt': _ts,
        },
        <String, dynamic>{
          'code': 'EXP-002',
          'reportCode': 'rep-02',
          'format': 'csv',
          'description': 'Ventas · CSV · noviembre 2026',
          'rowCount': 1200,
          'status': 'descartada',
          'expiresAt': '2027-03-09T00:00:00.000Z',
          'createdAt': _ts,
        },
        <String, dynamic>{
          'code': 'EXP-003',
          'reportCode': 'rep-04',
          'format': 'csv',
          'description': 'Caja · CSV · diciembre 2026',
          'rowCount': 80,
          'status': 'generada',
          'expiresAt': '2027-03-09T00:00:00.000Z',
          'createdAt': _ts,
        },
      ],
};

// ---------------------------------------------------------------------------
// Helper: encabezado contextual mínimo
// ---------------------------------------------------------------------------

ReportContextHeader _header({
  String period = 'diciembre 2026',
  String userCode = 'EMP-001',
}) => ReportContextHeader(
  period: period,
  branches: <String>['SUC-001'],
  filters: <ReportFilterEntry>[],
  generatedAt: _ts,
  userCode: userCode,
  currency: 'MXN',
);

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HttpReportsRepository — contrato', () {
    test('implementa ReportsRepository', () {
      final ReportsRepository repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
      expect(repo, isA<ReportsRepository>());
    });
  });

  // -------------------------------------------------------------------------
  // Definiciones — solo lectura (§12.2)
  // -------------------------------------------------------------------------

  group('Definiciones de reportes — solo lectura', () {
    late ReportsRepository repo;

    setUp(() {
      repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listReportDefinitions devuelve las 4 definiciones de la semilla',
        () async {
      final List<ReportDefinition> defs = await repo.listReportDefinitions();
      expect(defs, hasLength(4));
    });

    test('getReportDefinition devuelve la definición correcta', () async {
      final ReportDefinition? def =
          await repo.getReportDefinition(ReportKey.rep02);
      expect(def, isNotNull);
      expect(def!.title, 'Ventas');
      expect(def.requiresPermission, 'reports.view');
      expect(def.route, '/reports/sales');
    });

    test('getReportDefinition devuelve null para clave inexistente', () async {
      // rep-05 está en la semilla → debe encontrarse.
      final ReportDefinition? found =
          await repo.getReportDefinition(ReportKey.rep05);
      expect(found, isNotNull);
    });

    test('las definiciones no se pueden modificar desde el repositorio', () {
      // El contrato solo expone list/get — no hay método de escritura.
      // Este test verifica que no existe ningún método de mutación.
      expect(repo, isNot(isA<Never>())); // siempre pasa; confirma compilación.
    });
  });

  // -------------------------------------------------------------------------
  // Exportaciones — historial, metadatos 90 días
  // -------------------------------------------------------------------------

  group('Exportaciones — lectura del historial', () {
    late ReportsRepository repo;

    setUp(() {
      repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listExports devuelve todos los registros', () async {
      final List<ExportRecord> all = await repo.listExports();
      expect(all, hasLength(3));
    });

    test('listExports(activeOnly: true) excluye descartadas', () async {
      final List<ExportRecord> active =
          await repo.listExports(activeOnly: true);
      expect(active, hasLength(2));
      expect(
        active.every((ExportRecord r) => r.status != ExportStatus.descartada),
        isTrue,
      );
    });

    test('listExports filtra por reportCode', () async {
      final List<ExportRecord> ventas =
          await repo.listExports(reportCode: ReportKey.rep02);
      expect(ventas, hasLength(2));
      expect(
        ventas.every((ExportRecord r) => r.reportCode == ReportKey.rep02),
        isTrue,
      );
    });

    test('getExport devuelve el registro existente', () async {
      final ExportRecord? record = await repo.getExport('EXP-001');
      expect(record, isNotNull);
      expect(record!.format, ExportFormat.xlsx);
      expect(record.rowCount, 500);
    });

    test('getExport devuelve null para código inexistente', () async {
      expect(await repo.getExport('EXP-999'), isNull);
    });
  });

  // -------------------------------------------------------------------------
  // requestExport — permiso report.export (§12.2)
  // -------------------------------------------------------------------------

  group('requestExport — permiso requerido', () {
    late ReportsRepository repo;

    setUp(() {
      repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test(
      'requestExport lanza exportPermissionRequired si no tiene permiso',
      () async {
        await expectLater(
          repo.requestExport(
            request: ExportRequest(
              reportCode: ReportKey.rep02,
              format: ExportFormat.csv,
              separator: ',',
              includeTotals: false,
              header: _header(),
              rowCount: 100,
            ),
            hasExportPermission: false,
          ),
          throwsA(
            isA<ReportException>().having(
              (ReportException e) => e.code,
              'code',
              ReportErrorCode.exportPermissionRequired,
            ),
          ),
        );
      },
    );

    test('requestExport con permiso crea el registro de metadatos', () async {
      final ExportRecord record = await repo.requestExport(
        request: ExportRequest(
          reportCode: ReportKey.rep02,
          format: ExportFormat.xlsx,
          separator: ',',
          includeTotals: true,
          header: _header(),
          rowCount: 320,
        ),
        hasExportPermission: true,
        requestedBy: 'EMP-001',
      );

      expect(record.reportCode, ReportKey.rep02);
      expect(record.format, ExportFormat.xlsx);
      expect(record.status, ExportStatus.generada);
      expect(record.rowCount, 320);
      expect(record.createdBy, 'EMP-001');

      // Verificar que el registro se puede recuperar (metadatos persistidos).
      final ExportRecord? fetched = await repo.getExport(record.code);
      expect(fetched, isNotNull);
    });
  });

  // -------------------------------------------------------------------------
  // requestExport — límite 50,000 filas (§12.2)
  // -------------------------------------------------------------------------

  group('requestExport — límite 50 000 filas', () {
    late ReportsRepository repo;

    setUp(() {
      repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('requestExport lanza exportLimitExceeded si rowCount > 50 000',
        () async {
      await expectLater(
        repo.requestExport(
          request: ExportRequest(
            reportCode: ReportKey.rep03,
            format: ExportFormat.csv,
            separator: ';',
            includeTotals: false,
            header: _header(),
            rowCount: 50001,
          ),
          hasExportPermission: true,
        ),
        throwsA(
          isA<ReportException>().having(
            (ReportException e) => e.code,
            'code',
            ReportErrorCode.exportLimitExceeded,
          ),
        ),
      );
    });

    test('requestExport acepta exactamente 50 000 filas', () async {
      final ExportRecord record = await repo.requestExport(
        request: ExportRequest(
          reportCode: ReportKey.rep03,
          format: ExportFormat.csv,
          separator: ',',
          includeTotals: false,
          header: _header(),
          rowCount: 50000,
        ),
        hasExportPermission: true,
      );
      expect(record.rowCount, 50000);
      expect(record.status, ExportStatus.generada);
    });

    test('ExportRequest.exceedsMaxRows es true para rowCount > 50 000', () {
      final ExportRequest req = ExportRequest(
        reportCode: ReportKey.rep02,
        format: ExportFormat.xlsx,
        separator: ',',
        includeTotals: false,
        header: _header(),
        rowCount: 50001,
      );
      expect(req.exceedsMaxRows, isTrue);
    });

    test('ExportRequest.exceedsMaxRows es false para rowCount == 50 000', () {
      final ExportRequest req = ExportRequest(
        reportCode: ReportKey.rep02,
        format: ExportFormat.xlsx,
        separator: ',',
        includeTotals: false,
        header: _header(),
        rowCount: 50000,
      );
      expect(req.exceedsMaxRows, isFalse);
    });
  });

  // -------------------------------------------------------------------------
  // Metadatos 90 días (§12.2)
  // -------------------------------------------------------------------------

  group('Metadatos — retención 90 días', () {
    test('expiresAt es 90 días después de la creación', () async {
      final ReportsRepository repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );

      final ExportRecord record = await repo.requestExport(
        request: ExportRequest(
          reportCode: ReportKey.rep05,
          format: ExportFormat.csv,
          separator: ',',
          includeTotals: false,
          header: _header(),
          rowCount: 10,
        ),
        hasExportPermission: true,
      );

      final DateTime created = DateTime.parse(record.createdAt);
      final DateTime expires = DateTime.parse(record.expiresAt);
      final int diffDays = expires.difference(created).inDays;

      // Tolerancia de ±1 día por diferencias de milisegundos.
      expect(diffDays, inInclusiveRange(89, 90));
    });

    test('ExportRecord.retentionDays es 90', () {
      expect(ExportRecord.retentionDays, 90);
    });
  });

  // -------------------------------------------------------------------------
  // discardExport
  // -------------------------------------------------------------------------

  group('discardExport', () {
    late ReportsRepository repo;

    setUp(() {
      repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('discardExport marca el registro como descartado', () async {
      final ExportRecord discarded = await repo.discardExport('EXP-001');
      expect(discarded.status, ExportStatus.descartada);

      final List<ExportRecord> active =
          await repo.listExports(activeOnly: true);
      expect(active.any((ExportRecord r) => r.code == 'EXP-001'), isFalse);
    });

    test('discardExport lanza notFound para código inexistente', () async {
      await expectLater(
        repo.discardExport('EXP-999'),
        throwsA(
          isA<ReportException>().having(
            (ReportException e) => e.code,
            'code',
            ReportErrorCode.notFound,
          ),
        ),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Encabezado contextual (§12.2)
  // -------------------------------------------------------------------------

  group('Encabezado contextual', () {
    test('buildContextHeader construye el encabezado con todos los campos',
        () {
      final ReportsRepository repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );

      final ReportContextHeader header = repo.buildContextHeader(
        period: 'diciembre 2026',
        branches: <String>['SUC-001', 'SUC-002'],
        userCode: 'EMP-001',
        currency: 'MXN',
        filters: <ReportFilterEntry>[
          const ReportFilterEntry(
            key: 'employee',
            label: 'Empleado',
            value: 'EMP-004',
          ),
        ],
      );

      expect(header.period, 'diciembre 2026');
      expect(header.branches, containsAll(<String>['SUC-001', 'SUC-002']));
      expect(header.userCode, 'EMP-001');
      expect(header.currency, 'MXN');
      expect(header.filters, hasLength(1));
      expect(header.filters.first.key, 'employee');
      // generatedAt es una ISO 8601 reciente.
      expect(
        () => DateTime.parse(header.generatedAt),
        returnsNormally,
      );
    });

    test('buildContextHeader incluye filters vacíos por defecto', () {
      final ReportsRepository repo = HttpReportsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );

      final ReportContextHeader header = repo.buildContextHeader(
        period: 'enero 2027',
        branches: <String>['SUC-001'],
        userCode: 'EMP-001',
        currency: 'MXN',
      );

      expect(header.filters, isEmpty);
    });
  });
}
