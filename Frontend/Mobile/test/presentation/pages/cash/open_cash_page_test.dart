// Ticket FL-F4-11 — CAJ-02 Abrir caja.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/open_cash_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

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

class _FakeCash extends HttpCashRepository {
  _FakeCash({this.sessions = const <CashSession>[]})
      : super(apiClient: ApiClient());

  final List<CashSession> sessions;
  int openCalls = 0;
  String? lastEmployee;
  String? lastBranch;
  num? lastFund;

  @override
  Future<CashSession?> getOpenSession(String employeeCode) async {
    for (final s in sessions) {
      if (s.employeeCode == employeeCode &&
          s.status == CashSessionStatus.abierta) {
        return s;
      }
    }
    // El alta vía openSession queda disponible como sesión abierta.
    for (final s in sessions) {
      if (s.employeeCode == employeeCode &&
          s.status == CashSessionStatus.abierta) {
        return s;
      }
    }
    return _opened;
  }

  CashSession? _opened;

  @override
  Future<List<CashMovement>> listMovements(
    CashSessionCode sessionCode,
  ) async =>
      const <CashMovement>[];

  @override
  Future<num> computeExpectedCash(CashSessionCode sessionCode) async =>
      _opened?.initialFund ?? 0;

  @override
  Future<List<CashSession>> listSessions({String? status}) async =>
      List<CashSession>.of(sessions);

  @override
  Future<CashSession> openSession({
    required String employeeCode,
    required String branchCode,
    num initialFund = 0,
    String? terminalCode,
  }) async {
    openCalls++;
    lastEmployee = employeeCode;
    lastBranch = branchCode;
    lastFund = initialFund;
    if (_opened != null ||
        sessions.any(
          (s) =>
              s.employeeCode == employeeCode &&
              s.status == CashSessionStatus.abierta,
        )) {
      throw const CashException(
        code: CashErrorCode.sessionAlreadyOpen,
        message: 'Ya existe una sesión de caja abierta.',
      );
    }
    _opened = CashSession(
      code: 'CAJ-NEW',
      employeeCode: employeeCode,
      branchCode: branchCode,
      openedAt: '2026-12-11T10:00:00.000Z',
      initialFund: initialFund,
      status: CashSessionStatus.abierta,
      createdAt: '2026-12-11T10:00:00.000Z',
    );
    return _opened!;
  }
}

CashSession _closed(String code, String closedAt, num counted) => CashSession(
      code: code,
      employeeCode: 'EMP-003',
      branchCode: 'SUC-001',
      openedAt: '2026-12-09T08:00:00.000Z',
      initialFund: 500,
      status: CashSessionStatus.cerrada,
      closedAt: closedAt,
      expectedCash: counted,
      countedCash: counted,
      createdAt: '2026-12-09T08:00:00.000Z',
    );

Widget _wiredApp(_FakeCash cash) => ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth()),
        cashRepositoryProvider.overrideWithValue(cash),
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
        routerConfig: createAppRouter(initialLocation: '/cash/open'),
      ),
    );

void main() {
  testWidgets('OpenCashPage renderiza campo y botón', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: OpenCashPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Abrir caja'), findsOneWidget);
    expect(find.text('Abrir'), findsOneWidget);
  });

  testWidgets('OpenCashPage sugiere monto del último cierre', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: OpenCashPage(suggestedAmount: '500')),
    );
    await tester.pumpAndSettle();

    expect(find.text('500'), findsOneWidget);
  });

  testWidgets('OpenCashPage llama onOpen', (WidgetTester tester) async {
    String? openedAmount;
    await tester.pumpWidget(
      MaterialApp(
        home: OpenCashPage(onOpen: (amount) async => openedAmount = amount),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '200');
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    expect(openedAmount, '200');
  });

  group('cableado con CashViewModel', () {
    testWidgets('sugiere el fondo del cierre más reciente', (tester) async {
      final cash = _FakeCash(
        sessions: <CashSession>[
          _closed('CAJ-OLD', '2026-12-09T20:00:00.000Z', 400),
          _closed('CAJ-LAST', '2026-12-10T20:00:00.000Z', 750),
        ],
      );
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      expect(find.text('750'), findsOneWidget);
    });

    testWidgets('sin cierres previos sugiere 0 y abre con el monto dado',
        (tester) async {
      final cash = _FakeCash();
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '200');
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(cash.openCalls, 1);
      expect(cash.lastEmployee, 'EMP-003');
      expect(cash.lastBranch, 'SUC-001');
      expect(cash.lastFund, 200);
      expect(find.text('Caja abierta'), findsOneWidget);
    });

    testWidgets('monto inválido no llama al repositorio', (tester) async {
      final cash = _FakeCash();
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(cash.openCalls, 0);
      expect(
        find.text('Ingresa un fondo inicial válido mayor o igual a cero.'),
        findsOneWidget,
      );
    });

    testWidgets('con caja ya abierta muestra el error y no abre otra',
        (tester) async {
      final cash = _FakeCash(
        sessions: const <CashSession>[
          CashSession(
            code: 'CAJ-OPEN',
            employeeCode: 'EMP-003',
            branchCode: 'SUC-001',
            openedAt: '2026-12-11T08:00:00.000Z',
            initialFund: 500,
            status: CashSessionStatus.abierta,
            createdAt: '2026-12-11T08:00:00.000Z',
          ),
        ],
      );
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '100');
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ya existe una sesión de caja abierta.'),
        findsOneWidget,
      );
      expect(find.byType(OpenCashPage), findsOneWidget);
    });
  });
}
