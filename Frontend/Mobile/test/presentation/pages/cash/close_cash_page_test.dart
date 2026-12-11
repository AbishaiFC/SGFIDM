// Ticket FL-F4-12 — CAJ-03/05 Cerrar caja y resumen.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/close_cash_page.dart';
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
  _FakeCash() : super(apiClient: ApiClient());

  CashSession? _session = const CashSession(
    code: 'CAJ-001',
    employeeCode: 'EMP-003',
    branchCode: 'SUC-001',
    openedAt: '2026-12-11T08:00:00.000Z',
    initialFund: 500,
    status: CashSessionStatus.abierta,
    createdAt: '2026-12-11T08:00:00.000Z',
  );

  final List<CashMovement> _movements = <CashMovement>[
    const CashMovement(
      code: 'MOV-1',
      cashSessionCode: 'CAJ-001',
      type: CashMovementType.entradaManual,
      amount: 100,
      affectsPhysicalCash: true,
      createdAt: '2026-12-11T09:00:00.000Z',
    ),
  ];

  int closeCalls = 0;
  num? lastCounted;
  String? lastReason;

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
  Future<CashCloseResult> closeSession({
    required CashSessionCode sessionCode,
    required num countedCash,
    String? differenceReason,
  }) async {
    closeCalls++;
    lastCounted = countedCash;
    lastReason = differenceReason;
    final expected = await computeExpectedCash(sessionCode);
    final closed = CashSession(
      code: sessionCode,
      employeeCode: _session?.employeeCode ?? 'EMP-003',
      branchCode: _session?.branchCode ?? 'SUC-001',
      openedAt: '2026-12-11T08:00:00.000Z',
      initialFund: _session?.initialFund ?? 500,
      status: CashSessionStatus.cerrada,
      closedAt: '2026-12-11T20:00:00.000Z',
      expectedCash: expected,
      countedCash: countedCash,
      difference: countedCash - expected,
      createdAt: '2026-12-11T08:00:00.000Z',
    );
    _session = null;
    return CashCloseResult(
      session: closed,
      expectedCash: expected,
      countedCash: countedCash,
      difference: countedCash - expected,
      differenceReason: differenceReason,
    );
  }
}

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
        routerConfig: createAppRouter(initialLocation: '/cash/close'),
      ),
    );

void main() {
  testWidgets('CloseCashPage renderiza campos y botón', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CloseCashPage(expectedAmount: '500.00')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cerrar caja'), findsOneWidget);
    expect(find.text('Monto esperado: 500.00'), findsOneWidget);
    expect(find.text('Cerrar'), findsOneWidget);
  });

  testWidgets('CloseCashPage llama onClose', (WidgetTester tester) async {
    String? counted;
    String? reason;
    await tester.pumpWidget(
      MaterialApp(
        home: CloseCashPage(
          onClose: (c, r) async {
            counted = c;
            reason = r;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '490');
    await tester.enterText(find.byType(TextField).last, 'Faltante');
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    expect(counted, '490');
    expect(reason, 'Faltante');
  });

  group('cableado con CashViewModel', () {
    testWidgets('esperado desde computeExpectedCash y diferencia cero cierra',
        (tester) async {
      final cash = _FakeCash();
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      expect(find.text('Monto esperado: 600.00'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '600');
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();

      expect(cash.closeCalls, 1);
      expect(cash.lastCounted, 600);
      expect(cash.lastReason, isNull);
      expect(find.text('Resumen de cierre'), findsOneWidget);
      expect(find.text('Monto contado: 600.00'), findsOneWidget);
      expect(find.text('Diferencia: 0.00'), findsOneWidget);
      // Resumen inmutable: sin campos editables.
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text('Volver a caja'));
      await tester.pumpAndSettle();
      expect(find.text('Caja cerrada'), findsOneWidget);
    });

    testWidgets('diferencia negativa con motivo presenta el resumen',
        (tester) async {
      final cash = _FakeCash();
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '590');
      await tester.enterText(find.byType(TextField).last, 'Faltante');
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();

      expect(cash.closeCalls, 1);
      expect(cash.lastReason, 'Faltante');
      expect(find.text('Monto esperado: 600.00'), findsOneWidget);
      expect(find.text('Monto contado: 590.00'), findsOneWidget);
      expect(find.text('Diferencia: -10.00'), findsOneWidget);
      expect(find.text('Motivo: Faltante'), findsOneWidget);
    });

    testWidgets('diferencia sin motivo es rechazada sin cerrar',
        (tester) async {
      final cash = _FakeCash();
      await tester.pumpWidget(_wiredApp(cash));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '590');
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();

      expect(cash.closeCalls, 0);
      expect(find.text('La diferencia requiere un motivo.'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
    });
  });
}
