// Ticket FL-F4-14 — REP-01 Centro de reportes.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/data/repositories/reports_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/reports/reports_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class _FakeAuth extends HttpAuthRepository {
  _FakeAuth() : super(apiClient: ApiClient());

  @override
  Future<AuthUser?> getCurrentUser() async => const AuthUser(
        code: 'EMP-003',
        name: 'Ana',
        rol: 'Propietario',
        branches: <String>['SUC-001'],
        cuentaBloqueada: false,
        intentosFallidos: 0,
      );

  @override
  Future<Session?> getCurrentSession() async => const Session(
        id: 'SES-TEST',
        accountCode: 'EMP-003',
        roleCode: 'ROL-OWNER',
        activeBranchCode: 'SUC-001',
        terminalCode: 'POS-001',
        startedAt: '2026-12-11T00:00:00.000Z',
        expiresAt: '2026-12-12T00:00:00.000Z',
        lastActivityAt: '2026-12-11T00:00:00.000Z',
        status: SessionStatus.active,
      );
}

class _FakeSessionVm extends SessionViewModel {
  _FakeSessionVm(super.auth, {required this.export});

  final bool export;

  @override
  bool can(PermissionKey permission) =>
      permission == PermissionKeys.reportExport ? export : true;
}

class _FakeReports extends HttpReportsRepository {
  _FakeReports({this.definitions = const <ReportDefinition>[]})
      : super(apiClient: ApiClient());

  final List<ReportDefinition> definitions;
  bool fail = false;
  int exportCalls = 0;
  ReportKey? lastReportCode;
  ExportFormat? lastFormat;
  bool? lastHasPermission;
  String? lastRequestedBy;
  String? lastPeriod;
  String? lastCurrency;

  @override
  Future<List<ReportDefinition>> listReportDefinitions() async =>
      List<ReportDefinition>.of(definitions);

  @override
  Future<ExportRecord> requestExport({
    required ExportRequest request,
    required bool hasExportPermission,
    String? requestedBy,
  }) async {
    exportCalls++;
    lastReportCode = request.reportCode;
    lastFormat = request.format;
    lastHasPermission = hasExportPermission;
    lastRequestedBy = requestedBy;
    lastPeriod = request.header.period;
    lastCurrency = request.header.currency;
    if (!hasExportPermission) {
      throw const ReportException(
        code: ReportErrorCode.exportPermissionRequired,
        message: 'Se requiere el permiso report.export para exportar datos.',
      );
    }
    if (fail) {
      throw const ReportException(
        code: ReportErrorCode.server,
        message: 'Error del servidor',
      );
    }
    return ExportRecord(
      code: 'EXP-001',
      reportCode: request.reportCode,
      format: request.format,
      description: 'Exportación de prueba',
      rowCount: request.rowCount,
      status: ExportStatus.generada,
      expiresAt: '2027-03-11T10:00:00.000Z',
      createdAt: '2026-12-11T10:00:00.000Z',
      createdBy: requestedBy,
    );
  }
}

class _FakeBusiness extends HttpBusinessRepository {
  _FakeBusiness() : super(apiClient: ApiClient());

  @override
  Future<Business> getBusiness() async => const Business(
        code: 'BIZ-001',
        name: 'Negocio',
        currency: 'MXN',
        currencyLocked: false,
        flags: BusinessModeFlags(
          sucursalesMultiples: false,
          empleadosRegistrados: false,
        ),
        state: BusinessState.operational,
        implicitBranchCode: 'SUC-001',
        createdAt: '2026-12-07T09:00:00.000Z',
      );
}

const List<ReportDefinition> _definitions = <ReportDefinition>[
  ReportDefinition(
    code: ReportKey.rep02,
    title: 'Ventas por período',
    description: 'Totales de venta del período en la sucursal activa.',
    route: '/reports',
    requiresPermission: 'reports.view',
  ),
  ReportDefinition(
    code: ReportKey.rep03,
    title: 'Inventario actual',
    description: 'Existencias actuales por producto.',
    route: '/reports',
    requiresPermission: 'reports.view',
  ),
];

Widget _wiredApp(_FakeReports reports, {required bool canExport}) =>
    ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth()),
        shellBusinessProvider.overrideWithValue(_FakeBusiness()),
        reportsRepositoryProvider.overrideWithValue(reports),
        sessionViewModelProvider.overrideWith(
          (ref, auth) => _FakeSessionVm(auth, export: canExport),
        ),
        shellContextProvider.overrideWith(
          (ref) => Future.value(
            const ShellContext(
              nameNegocio: '',
              nameUser: '',
              rol: 'Administrador',
              mode: 'solo',
              unreadCount: 0,
            ),
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/reports'),
      ),
    );

void main() {
  testWidgets('ReportsPage renderiza lista de reportes',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReportsPage(reports: ['Ventas', 'Inventario']),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ventas'), findsOneWidget);
    expect(find.text('Inventario'), findsOneWidget);
  });

  testWidgets('ReportsPage muestra sin reportes', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ReportsPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin reportes'), findsOneWidget);
  });

  testWidgets('ReportsPage tap en reporte', (WidgetTester tester) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: ReportsPage(
          reports: const ['Ventas'],
          onReportTap: (i) => tapped = i,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ventas'));
    await tester.pumpAndSettle();

    expect(tapped, 0);
  });

  group('cableado con ReportsViewModel', () {
    testWidgets('lista visible y consulta sin exportar', (tester) async {
      final reports = _FakeReports(definitions: _definitions);
      await tester.pumpWidget(_wiredApp(reports, canExport: false));
      await tester.pumpAndSettle();

      expect(find.text('Ventas por período'), findsOneWidget);
      expect(find.text('Inventario actual'), findsOneWidget);
      expect(find.byTooltip('Exportar'), findsNothing);

      await tester.tap(find.text('Ventas por período'));
      await tester.pumpAndSettle();

      expect(
        find.text('Totales de venta del período en la sucursal activa.'),
        findsOneWidget,
      );
      expect(reports.exportCalls, 0);
    });

    testWidgets('exportación permitida crea el registro', (tester) async {
      final reports = _FakeReports(definitions: _definitions);
      await tester.pumpWidget(_wiredApp(reports, canExport: true));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Exportar'), findsWidgets);

      await tester.tap(find.byTooltip('Exportar').first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Exportar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(reports.exportCalls, 1);
      expect(reports.lastReportCode, ReportKey.rep02);
      expect(reports.lastFormat, ExportFormat.csv);
      expect(reports.lastHasPermission, isTrue);
      expect(reports.lastRequestedBy, 'EMP-003');
      expect(reports.lastCurrency, 'MXN');
      expect(reports.lastPeriod, isNotNull);
      expect(find.text('Exportación creada: EXP-001'), findsOneWidget);
    });

    testWidgets('error de exportación se muestra en la página',
        (tester) async {
      final reports = _FakeReports(definitions: _definitions)..fail = true;
      await tester.pumpWidget(_wiredApp(reports, canExport: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Exportar').first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Exportar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(reports.exportCalls, 1);
      expect(find.text('Error del servidor'), findsOneWidget);
    });

    testWidgets('lista vacía muestra estado vacío', (tester) async {
      final reports = _FakeReports();
      await tester.pumpWidget(_wiredApp(reports, canExport: true));
      await tester.pumpAndSettle();

      expect(find.text('Sin reportes'), findsOneWidget);
    });
  });
}
