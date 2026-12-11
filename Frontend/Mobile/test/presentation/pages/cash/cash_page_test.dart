// Ticket FL-F4-10 — CAJ-01 Caja / sesión activa.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/cash_page.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/close_cash_page.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/open_cash_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

const CashSession _openSession = CashSession(
  code: 'CAJ-001',
  employeeCode: 'EMP-003',
  branchCode: 'SUC-001',
  openedAt: '2026-12-11T08:00:00.000Z',
  initialFund: 500,
  status: CashSessionStatus.abierta,
  createdAt: '2026-12-11T08:00:00.000Z',
);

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
  _FakeCash({this._session, List<CashMovement>? movements})
      : _movements = List<CashMovement>.of(movements ?? const <CashMovement>[]),
        super(apiClient: ApiClient());

  CashSession? _session;
  final List<CashMovement> _movements;
  bool failAdd = false;
  int openCalls = 0;
  CashMovementType? lastType;
  num? lastAmount;

  @override
  Future<CashSession?> getOpenSession(String employeeCode) async => _session;

  @override
  Future<List<CashMovement>> listMovements(
    CashSessionCode sessionCode,
  ) async =>
      List<CashMovement>.of(_movements);

  @override
  Future<num> computeExpectedCash(CashSessionCode sessionCode) async {
    var total = _session?.initialFund ?? 0;
    for (final m in _movements) {
      switch (m.type) {
        case CashMovementType.fondoInicial:
        case CashMovementType.ventaEfectivo:
        case CashMovementType.entradaManual:
          total += m.amount;
        case CashMovementType.salidaManual:
        case CashMovementType.cancelacionEfectivo:
        case CashMovementType.reembolsoEfectivo:
          total -= m.amount;
        case CashMovementType.contrario:
          break;
      }
    }
    return total;
  }

  @override
  Future<CashMovement> addMovement({
    required CashSessionCode sessionCode,
    required CashMovementType type,
    required num amount,
    String? reason,
    String? note,
  }) async {
    lastType = type;
    lastAmount = amount;
    if (failAdd) throw Exception('fallo al registrar');
    final movement = CashMovement(
      code: 'MOV-${_movements.length + 1}',
      cashSessionCode: sessionCode,
      type: type,
      amount: amount,
      reason: reason,
      affectsPhysicalCash: true,
      createdAt: '2026-12-11T10:00:00.000Z',
    );
    _movements.add(movement);
    return movement;
  }

  @override
  Future<CashSession> openSession({
    required String employeeCode,
    required String branchCode,
    num initialFund = 0,
    String? terminalCode,
  }) async {
    openCalls++;
    if (_session != null) {
      throw const CashException(
        code: CashErrorCode.sessionAlreadyOpen,
        message: 'Ya existe una sesión de caja abierta.',
      );
    }
    _session = CashSession(
      code: 'CAJ-NEW',
      employeeCode: employeeCode,
      branchCode: branchCode,
      openedAt: '2026-12-11T10:00:00.000Z',
      initialFund: initialFund,
      status: CashSessionStatus.abierta,
      createdAt: '2026-12-11T10:00:00.000Z',
    );
    return _session!;
  }
}

CashMovement _movement(CashMovementType type, num amount) => CashMovement(
      code: 'MOV-SEED',
      cashSessionCode: 'CAJ-001',
      type: type,
      amount: amount,
      affectsPhysicalCash: true,
      createdAt: '2026-12-11T09:00:00.000Z',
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
        routerConfig: createAppRouter(initialLocation: '/cash'),
      ),
    );

void main() {
  testWidgets('CashPage muestra caja cerrada', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CashPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Caja cerrada'), findsOneWidget);
    expect(find.text('Abrir caja'), findsOneWidget);
  });

  testWidgets('CashPage muestra caja abierta', (WidgetTester tester) async {
    var movementCalled = false;
    var closeCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: CashPage(
          isOpen: true,
          balance: '100.00',
          onMovement: () => movementCalled = true,
          onClose: () => closeCalled = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Caja abierta'), findsOneWidget);
    expect(find.text('Saldo: 100.00'), findsOneWidget);

    await tester.tap(find.text('Registrar movimiento'));
    await tester.pumpAndSettle();
    expect(movementCalled, isTrue);

    await tester.tap(find.text('Cerrar caja'));
    await tester.pumpAndSettle();
    expect(closeCalled, isTrue);
  });

  group('cableado con CashViewModel', () {
    testWidgets('sin sesión muestra cerrada y navega a abrir',
        (tester) async {
      await tester.pumpWidget(_wiredApp(_FakeCash()));
      await tester.pumpAndSettle();

      expect(find.text('Caja cerrada'), findsOneWidget);
      expect(find.text('Abrir caja'), findsOneWidget);
      expect(find.text('Cerrar caja'), findsNothing);

      await tester.tap(find.text('Abrir caja'));
      await tester.pumpAndSettle();

      expect(find.byType(OpenCashPage), findsOneWidget);
    });

    testWidgets('con sesión muestra saldo, movimientos y bloquea reapertura',
        (tester) async {
      final cash = _FakeCash(
        session: _openSession,
        movements: <CashMovement>[
          _movement(CashMovementType.entradaManual, 100),
        ],
      );
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      expect(find.text('Caja abierta'), findsOneWidget);
      expect(find.text('Saldo: 600.00'), findsOneWidget);
      expect(find.text('Entrada manual — \$100'), findsOneWidget);
      // Una sola caja abierta por empleado: no se ofrece abrir otra.
      expect(find.text('Abrir caja'), findsNothing);
      expect(cash.openCalls, 0);

      await tester.tap(find.text('Cerrar caja'));
      await tester.pumpAndSettle();

      expect(find.byType(CloseCashPage), findsOneWidget);
    });

    testWidgets('registrar entrada actualiza el saldo esperado',
        (tester) async {
      final cash = _FakeCash(
        session: _openSession,
        movements: <CashMovement>[
          _movement(CashMovementType.entradaManual, 100),
        ],
      );
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Registrar movimiento'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '50');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(cash.lastType, CashMovementType.entradaManual);
      expect(cash.lastAmount, 50);
      expect(find.text('Saldo: 650.00'), findsOneWidget);
      expect(find.text('Entrada manual — \$50'), findsOneWidget);
    });

    testWidgets('caja abierta hace más de 24 h muestra aviso sin bloquear',
        (tester) async {
      final openedAt = DateTime.now()
          .toUtc()
          .subtract(const Duration(hours: 25))
          .toIso8601String();
      final aged = CashSession(
        code: 'CAJ-OLD',
        employeeCode: 'EMP-003',
        branchCode: 'SUC-001',
        openedAt: openedAt,
        initialFund: 500,
        status: CashSessionStatus.abierta,
        createdAt: openedAt,
      );
      await tester.pumpWidget(_wiredApp(_FakeCash(session: aged)));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Tu caja lleva abierta más de 24 horas'),
        findsOneWidget,
      );
      // La caja huérfana nunca se cierra sola: sigue operativa.
      expect(find.text('Caja abierta'), findsOneWidget);
      expect(find.text('Cerrar caja'), findsOneWidget);
    });

    testWidgets('caja recién abierta no muestra aviso de huérfana',
        (tester) async {
      final openedAt = DateTime.now()
          .toUtc()
          .subtract(const Duration(minutes: 30))
          .toIso8601String();
      final fresh = CashSession(
        code: 'CAJ-NEW',
        employeeCode: 'EMP-003',
        branchCode: 'SUC-001',
        openedAt: openedAt,
        initialFund: 500,
        status: CashSessionStatus.abierta,
        createdAt: openedAt,
      );
      await tester.pumpWidget(_wiredApp(_FakeCash(session: fresh)));
      await tester.pumpAndSettle();

      expect(find.textContaining('Tu caja lleva'), findsNothing);
    });

    testWidgets('fallo al registrar movimiento muestra error',
        (tester) async {
      final cash = _FakeCash(
        session: _openSession,
        movements: const <CashMovement>[],
      )..failAdd = true;
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Registrar movimiento'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '50');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(
        find.text('No se pudo registrar el movimiento. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(find.text('Saldo: 500.00'), findsOneWidget);
    });
  });
}
