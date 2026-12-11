// Ticket FL-F1-23 — ViewModel de reportes.
// Refs: Docs/01-Specs/Specs_v2.3.md §12.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/reports_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/reports_viewmodel.dart';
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

class MockReportsRepository implements ReportsRepository {
  MockReportsRepository({
    this.definitions = const [],
    this.exports = const [],
    this.shouldThrow = false,
  });

  final List<ReportDefinition> definitions;
  final List<ExportRecord> exports;
  final bool shouldThrow;

  final List<ExportRecord> requestedExports = <ExportRecord>[];
  final List<ExportCode> discardedExports = <ExportCode>[];
  final List<String> builtHeaders = <String>[];

  @override
  Future<List<ReportDefinition>> listReportDefinitions() async {
    if (shouldThrow) {
      throw const ReportException(
        code: ReportErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return definitions;
  }

  @override
  Future<ReportDefinition?> getReportDefinition(ReportKey code) async {
    if (shouldThrow) {
      throw const ReportException(
        code: ReportErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final d in definitions) {
      if (d.code == code) return d;
    }
    return null;
  }

  @override
  Future<List<ExportRecord>> listExports({
    ReportKey? reportCode,
    bool activeOnly = false,
  }) async {
    if (shouldThrow) {
      throw const ReportException(
        code: ReportErrorCode.server,
        message: 'Error de servidor',
      );
    }
    var result = exports;
    if (reportCode != null) {
      result = result.where((e) => e.reportCode == reportCode).toList();
    }
    if (activeOnly) {
      result = result.where((e) => e.status != ExportStatus.descartada).toList();
    }
    return result;
  }

  @override
  Future<ExportRecord?> getExport(ExportCode code) async {
    if (shouldThrow) {
      throw const ReportException(
        code: ReportErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final e in exports) {
      if (e.code == code) return e;
    }
    return null;
  }

  @override
  Future<ExportRecord> requestExport({
    required ExportRequest request,
    required bool hasExportPermission,
    String? requestedBy,
  }) async {
    if (shouldThrow) {
      throw const ReportException(
        code: ReportErrorCode.server,
        message: 'Error de servidor',
      );
    }
    if (!hasExportPermission) {
      throw const ReportException(
        code: ReportErrorCode.exportPermissionRequired,
        message: 'Se requiere el permiso report.export para exportar datos.',
      );
    }
    if (request.exceedsMaxRows) {
      throw const ReportException(
        code: ReportErrorCode.exportLimitExceeded,
        message: 'Límite de filas excedido.',
      );
    }
    final record = ExportRecord(
      code: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
      reportCode: request.reportCode,
      format: request.format,
      description: '${request.reportCode} · ${request.format}',
      rowCount: request.rowCount,
      status: ExportStatus.generada,
      expiresAt: '2026-12-10T09:00:00.000Z',
      createdAt: '2026-12-09T09:00:00.000Z',
      createdBy: requestedBy,
    );
    requestedExports.add(record);
    return record;
  }

  @override
  Future<ExportRecord> discardExport(ExportCode code) async {
    if (shouldThrow) {
      throw const ReportException(
        code: ReportErrorCode.server,
        message: 'Error de servidor',
      );
    }
    ExportRecord? found;
    for (final e in exports) {
      if (e.code == code) found = e;
    }
    if (found == null) {
      throw const ReportException(
        code: ReportErrorCode.notFound,
        message: 'Exportación no encontrada.',
      );
    }
    final existing = found;
    discardedExports.add(code);
    return ExportRecord(
      code: existing.code,
      reportCode: existing.reportCode,
      format: existing.format,
      description: existing.description,
      rowCount: existing.rowCount,
      status: ExportStatus.descartada,
      expiresAt: existing.expiresAt,
      createdAt: existing.createdAt,
      createdBy: existing.createdBy,
    );
  }

  @override
  ReportContextHeader buildContextHeader({
    required String period,
    required List<String> branches,
    required String userCode,
    required String currency,
    List<ReportFilterEntry> filters = const <ReportFilterEntry>[],
  }) {
    builtHeaders.add(period);
    return ReportContextHeader(
      period: period,
      branches: branches,
      filters: filters,
      generatedAt: '2026-12-09T09:00:00.000Z',
      userCode: userCode,
      currency: currency,
    );
  }
}

ReportDefinition _reportDefinition({
  required ReportKey code,
  required String title,
  required String description,
  required String route,
  required String requiresPermission,
}) =>
    ReportDefinition(
      code: code,
      title: title,
      description: description,
      route: route,
      requiresPermission: requiresPermission,
    );

ExportRecord _exportRecord({
  required ExportCode code,
  required ReportKey reportCode,
  required ExportFormat format,
  required String description,
  required int rowCount,
  required ExportStatus status,
  required String expiresAt,
  required String createdAt,
  String? createdBy,
}) =>
    ExportRecord(
      code: code,
      reportCode: reportCode,
      format: format,
      description: description,
      rowCount: rowCount,
      status: status,
      expiresAt: expiresAt,
      createdAt: createdAt,
      createdBy: createdBy,
    );

Future<SessionViewModel> _buildSession({
  String? activeBranch,
  bool canExport = true,
}) async {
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
    role: Role(
      code: 'ROL-ADMIN',
      name: 'Administrador',
      kind: RoleKind.predefined,
      description: 'Admin',
      permissions: canExport
          ? <PermissionKey>[PermissionKeys.reportExport]
          : <PermissionKey>[],
      scope: const RoleScope(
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
  group('ReportsViewModel — catálogo, encabezado y exportación', () {
    test('carga definiciones de reportes (solo lectura, T19)', () async {
      final repo = MockReportsRepository(
        definitions: <ReportDefinition>[
          _reportDefinition(
            code: ReportKey.rep02,
            title: 'Ventas',
            description: 'Reporte de ventas',
            route: '/reports/sales',
            requiresPermission: PermissionKeys.reportExport,
          ),
        ],
      );
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      await svm.loadDefinitions();

      expect(svm.definitions, hasLength(1));
      expect(svm.definitions.first.code, ReportKey.rep02);
      expect(svm.definitions.first.title, 'Ventas');
    });

    test('canExport true con permiso report.export (G11)', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001', canExport: true));

      expect(svm.canExport, isTrue);
    });

    test('canExport false sin permiso report.export (G11)', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001', canExport: false));

      expect(svm.canExport, isFalse);
    });

    test('buildContextHeader devuelve encabezado obligatorio (T20)', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final header = svm.buildContextHeader(
        period: 'mes',
        branches: <String>['SUC-001'],
        currency: 'MXN',
        filters: <ReportFilterEntry>[
          const ReportFilterEntry(key: 'sucursal', label: 'Sucursal', value: 'SUC-001'),
        ],
      );

      expect(header.period, 'mes');
      expect(header.branches, equals(<String>['SUC-001']));
      expect(header.filters, hasLength(1));
      expect(header.userCode, 'SUC-001');
      expect(header.currency, 'MXN');
      expect(header.generatedAt, isNotEmpty);
    });

    test('buildContextHeader lanza excepción sin sucursal activa', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: null));

      expect(
        () => svm.buildContextHeader(
          period: 'mes',
          branches: <String>[],
          currency: 'MXN',
        ),
        throwsA(isA<ReportException>()),
      );
    });

    test('loadExports carga historial de exportaciones', () async {
      final repo = MockReportsRepository(
        exports: <ExportRecord>[
          _exportRecord(
            code: 'EXP-001',
            reportCode: ReportKey.rep02,
            format: ExportFormat.csv,
            description: 'Ventas · CSV · mes',
            rowCount: 100,
            status: ExportStatus.generada,
            expiresAt: '2026-12-10T09:00:00.000Z',
            createdAt: '2026-12-09T09:00:00.000Z',
          ),
        ],
      );
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      await svm.loadExports();

      expect(svm.exports, hasLength(1));
      expect(svm.exports.first.code, 'EXP-001');
    });

    test('loadExports filtra por código de reporte', () async {
      final repo = MockReportsRepository(
        exports: <ExportRecord>[
          _exportRecord(
            code: 'EXP-001',
            reportCode: ReportKey.rep02,
            format: ExportFormat.csv,
            description: 'Ventas',
            rowCount: 100,
            status: ExportStatus.generada,
            expiresAt: '2026-12-10T09:00:00.000Z',
            createdAt: '2026-12-09T09:00:00.000Z',
          ),
          _exportRecord(
            code: 'EXP-002',
            reportCode: ReportKey.rep03,
            format: ExportFormat.xlsx,
            description: 'Inventario',
            rowCount: 200,
            status: ExportStatus.generada,
            expiresAt: '2026-12-10T09:00:00.000Z',
            createdAt: '2026-12-09T09:00:00.000Z',
          ),
        ],
      );
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      await svm.loadExports(reportCode: ReportKey.rep02);

      expect(svm.exports, hasLength(1));
      expect(svm.exports.first.reportCode, ReportKey.rep02);
    });

    test('requestExport solicita exportación con permiso (G11)', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final record = await svm.requestExport(
        reportCode: ReportKey.rep02,
        format: ExportFormat.csv,
        period: 'mes',
        currency: 'MXN',
        branches: <String>['SUC-001'],
        rowCount: 100,
        requestedBy: 'EMP-001',
      );

      expect(repo.requestedExports, hasLength(1));
      expect(record.reportCode, ReportKey.rep02);
      expect(record.status, ExportStatus.generada);
      expect(repo.builtHeaders, contains('mes'));
    });

    test('requestExport lanza excepción sin permiso report.export (G11)', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001', canExport: false));

      expect(
        () => svm.requestExport(
          reportCode: ReportKey.rep02,
          format: ExportFormat.csv,
          period: 'mes',
          currency: 'MXN',
          rowCount: 100,
        ),
        throwsA(isA<ReportException>()),
      );
    });

    test('requestExport lanza excepción si excede límite de filas', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      await expectLater(
        svm.requestExport(
          reportCode: ReportKey.rep02,
          format: ExportFormat.csv,
          period: 'mes',
          currency: 'MXN',
          rowCount: 50001,
        ),
        throwsA(
          isA<ReportException>().having(
            (e) => e.code,
            'code',
            ReportErrorCode.exportLimitExceeded,
          ),
        ),
      );
      expect(repo.requestedExports, isEmpty,
          reason: 'la policy rechaza antes de pedir la exportación');
    });

    test('requestExport acepta exactamente 50,000 filas', () async {
      final repo = MockReportsRepository();
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final record = await svm.requestExport(
        reportCode: ReportKey.rep02,
        format: ExportFormat.csv,
        period: 'mes',
        currency: 'MXN',
        rowCount: 50000,
        requestedBy: 'EMP-001',
      );

      expect(record.rowCount, 50000);
      expect(repo.requestedExports, hasLength(1));
    });

    test('discardExport marca exportación como descartada', () async {
      final repo = MockReportsRepository(
        exports: <ExportRecord>[
          _exportRecord(
            code: 'EXP-001',
            reportCode: ReportKey.rep02,
            format: ExportFormat.csv,
            description: 'Ventas',
            rowCount: 100,
            status: ExportStatus.generada,
            expiresAt: '2026-12-10T09:00:00.000Z',
            createdAt: '2026-12-09T09:00:00.000Z',
          ),
        ],
      );
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final result = await svm.discardExport('EXP-001');

      expect(repo.discardedExports, equals(<ExportCode>['EXP-001']));
      expect(result.status, ExportStatus.descartada);
    });

    test('getReportDefinition devuelve definición por código', () async {
      final repo = MockReportsRepository(
        definitions: <ReportDefinition>[
          _reportDefinition(
            code: ReportKey.rep04,
            title: 'Caja',
            description: 'Reporte de caja',
            route: '/reports/cash',
            requiresPermission: PermissionKeys.cashMovements,
          ),
        ],
      );
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final def = await svm.getReportDefinition(ReportKey.rep04);

      expect(def, isNotNull);
      expect(def?.title, 'Caja');
    });

    test('getExport devuelve registro por código', () async {
      final repo = MockReportsRepository(
        exports: <ExportRecord>[
          _exportRecord(
            code: 'EXP-001',
            reportCode: ReportKey.rep02,
            format: ExportFormat.csv,
            description: 'Ventas',
            rowCount: 100,
            status: ExportStatus.generada,
            expiresAt: '2026-12-10T09:00:00.000Z',
            createdAt: '2026-12-09T09:00:00.000Z',
          ),
        ],
      );
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));

      final record = await svm.getExport('EXP-001');

      expect(record, isNotNull);
      expect(record?.code, 'EXP-001');
    });

    test('dispose limpia el estado', () async {
      final repo = MockReportsRepository(
        definitions: <ReportDefinition>[
          _reportDefinition(
            code: ReportKey.rep02,
            title: 'Ventas',
            description: 'Reporte',
            route: '/reports/sales',
            requiresPermission: PermissionKeys.reportExport,
          ),
        ],
      );
      final svm = ReportsViewModel(repo, await _buildSession(activeBranch: 'SUC-001'));
      await svm.loadDefinitions();

      svm.dispose();

      expect(svm.definitions, isEmpty);
      expect(svm.exports, isEmpty);
    });
  });
}
