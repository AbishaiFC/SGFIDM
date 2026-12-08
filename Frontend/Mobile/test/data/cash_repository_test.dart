// Ticket FL-F1-11 — Repositorio de caja.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.5, §9.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';

// ---------------------------------------------------------------------------
// Semilla mínima
// ---------------------------------------------------------------------------

const String _ts = '2026-12-09T10:00:00.000Z';

Map<String, dynamic> _buildSeed({
  List<Map<String, dynamic>>? cashSessions,
  List<Map<String, dynamic>>? cashMovements,
}) => <String, dynamic>{
  'cash-sessions': cashSessions ?? <Map<String, dynamic>>[],
  'cash-movements': cashMovements ?? <Map<String, dynamic>>[],
};

/// Semilla estándar: una sesión abierta con fondo 500 + venta 300 + entrada 100
/// + salida 50 → esperado = 500+300+100-50 = 850.
Map<String, dynamic> _seedWithOpenSession() => _buildSeed(
  cashSessions: <Map<String, dynamic>>[
    <String, dynamic>{
      'code': 'CAJ-001',
      'employeeCode': 'EMP-001',
      'branchCode': 'SUC-001',
      'openedAt': _ts,
      'initialFund': 500,
      'status': 'abierta',
      'createdAt': _ts,
    },
  ],
  cashMovements: <Map<String, dynamic>>[
    <String, dynamic>{
      'code': 'MOVC-001',
      'cashSessionCode': 'CAJ-001',
      'type': 'fondo-inicial',
      'amount': 500,
      'affectsPhysicalCash': true,
      'createdAt': _ts,
    },
    <String, dynamic>{
      'code': 'MOVC-002',
      'cashSessionCode': 'CAJ-001',
      'type': 'venta-efectivo',
      'amount': 300,
      'affectsPhysicalCash': true,
      'createdAt': _ts,
    },
    <String, dynamic>{
      'code': 'MOVC-003',
      'cashSessionCode': 'CAJ-001',
      'type': 'entrada-manual',
      'amount': 100,
      'affectsPhysicalCash': true,
      'createdAt': _ts,
    },
    <String, dynamic>{
      'code': 'MOVC-004',
      'cashSessionCode': 'CAJ-001',
      'type': 'salida-manual',
      'amount': 50,
      'affectsPhysicalCash': true,
      'createdAt': _ts,
    },
  ],
);

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HttpCashRepository — contrato', () {
    test('implementa CashRepository', () {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
      expect(repo, isA<CashRepository>());
    });
  });

  // -------------------------------------------------------------------------
  // Sesiones — apertura
  // -------------------------------------------------------------------------

  group('Sesiones — apertura', () {
    test('openSession crea sesión con fondo inicial y movimiento fondo-inicial',
        () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );

      final CashSession session = await repo.openSession(
        employeeCode: 'EMP-001',
        branchCode: 'SUC-001',
        initialFund: 500,
      );

      expect(session.status, CashSessionStatus.abierta);
      expect(session.initialFund, 500);
      expect(session.employeeCode, 'EMP-001');

      final List<CashMovement> movements =
          await repo.listMovements(session.code);
      expect(
        movements.any((CashMovement m) => m.type == CashMovementType.fondoInicial),
        isTrue,
      );
    });

    test('openSession sin fondo no crea movimiento de fondo', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );

      final CashSession session = await repo.openSession(
        employeeCode: 'EMP-001',
        branchCode: 'SUC-001',
        initialFund: 0,
      );

      final List<CashMovement> movements =
          await repo.listMovements(session.code);
      expect(
        movements.any((CashMovement m) => m.type == CashMovementType.fondoInicial),
        isFalse,
      );
    });

    test('openSession lanza sessionAlreadyOpen si el empleado ya tiene una',
        () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-001',
                'employeeCode': 'EMP-001',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 200,
                'status': 'abierta',
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );

      await expectLater(
        repo.openSession(
          employeeCode: 'EMP-001',
          branchCode: 'SUC-001',
        ),
        throwsA(
          isA<CashException>().having(
            (CashException e) => e.code,
            'code',
            CashErrorCode.sessionAlreadyOpen,
          ),
        ),
      );
    });

    test('getOpenSession devuelve la sesión abierta del empleado', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(seedLoader: () async => _seedWithOpenSession()),
      );

      final CashSession? open = await repo.getOpenSession('EMP-001');
      expect(open, isNotNull);
      expect(open!.code, 'CAJ-001');

      final CashSession? none = await repo.getOpenSession('EMP-999');
      expect(none, isNull);
    });
  });

  // -------------------------------------------------------------------------
  // Fórmula oficial §9.2
  // -------------------------------------------------------------------------

  group('Fórmula oficial §9.2', () {
    test(
      'computeExpectedCash = fondo + ventas + entradas − cancelaciones − reembolsos − salidas',
      () async {
        final CashRepository repo = HttpCashRepository(
          apiClient:
              ApiClient(seedLoader: () async => _seedWithOpenSession()),
        );

        // fondo 500 (no suma movimiento fondo-inicial) + venta 300 + entrada 100 − salida 50
        final num expected = await repo.computeExpectedCash('CAJ-001');
        expect(expected, 850);
      },
    );

    test('computeExpectedCash descuenta cancelaciones y reembolsos', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-010',
                'employeeCode': 'EMP-002',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 1000,
                'status': 'abierta',
                'createdAt': _ts,
              },
            ],
            cashMovements: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'MOVC-010',
                'cashSessionCode': 'CAJ-010',
                'type': 'fondo-inicial',
                'amount': 1000,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
              <String, dynamic>{
                'code': 'MOVC-011',
                'cashSessionCode': 'CAJ-010',
                'type': 'venta-efectivo',
                'amount': 500,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
              <String, dynamic>{
                'code': 'MOVC-012',
                'cashSessionCode': 'CAJ-010',
                'type': 'cancelacion-efectivo',
                'amount': 200,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
              <String, dynamic>{
                'code': 'MOVC-013',
                'cashSessionCode': 'CAJ-010',
                'type': 'reembolso-efectivo',
                'amount': 100,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );
      // 1000 + 500 − 200 − 100 = 1200
      final num expected = await repo.computeExpectedCash('CAJ-010');
      expect(expected, 1200);
    });

    test('movimiento contrario deshace el efecto del movimiento original',
        () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-020',
                'employeeCode': 'EMP-003',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 500,
                'status': 'abierta',
                'createdAt': _ts,
              },
            ],
            cashMovements: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'MOVC-020',
                'cashSessionCode': 'CAJ-020',
                'type': 'fondo-inicial',
                'amount': 500,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
              <String, dynamic>{
                'code': 'MOVC-021',
                'cashSessionCode': 'CAJ-020',
                'type': 'entrada-manual',
                'amount': 200,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
              // Movimiento contrario que deshace MOVC-021
              <String, dynamic>{
                'code': 'MOVC-022',
                'cashSessionCode': 'CAJ-020',
                'type': 'contrario',
                'amount': 200,
                'reversesCode': 'MOVC-021',
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );
      // 500 + 200 (entrada) − 200 (contrario deshace la entrada) = 500
      final num expected = await repo.computeExpectedCash('CAJ-020');
      expect(expected, 500);
    });
  });

  // -------------------------------------------------------------------------
  // Cierre normal
  // -------------------------------------------------------------------------

  group('Cierre de sesión', () {
    test('closeSession calcula diferencia y marca cerrada', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient:
            ApiClient(seedLoader: () async => _seedWithOpenSession()),
      );

      // expectedCash = 850 (calculado arriba); contamos 900
      final CashCloseResult result = await repo.closeSession(
        sessionCode: 'CAJ-001',
        countedCash: 900,
      );

      expect(result.session.status, CashSessionStatus.cerrada);
      expect(result.expectedCash, 850);
      expect(result.countedCash, 900);
      expect(result.difference, 50); // 900 − 850
    });

    test('closeSession lanza sessionAlreadyClosed si ya está cerrada', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-030',
                'employeeCode': 'EMP-001',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 0,
                'status': 'cerrada',
                'closedAt': _ts,
                'expectedCash': 0,
                'countedCash': 0,
                'difference': 0,
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );

      await expectLater(
        repo.closeSession(sessionCode: 'CAJ-030', countedCash: 0),
        throwsA(
          isA<CashException>().having(
            (CashException e) => e.code,
            'code',
            CashErrorCode.sessionAlreadyClosed,
          ),
        ),
      );
    });

    test('closeSession lanza notFound para sesión inexistente', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );

      await expectLater(
        repo.closeSession(sessionCode: 'CAJ-999', countedCash: 0),
        throwsA(
          isA<CashException>().having(
            (CashException e) => e.code,
            'code',
            CashErrorCode.notFound,
          ),
        ),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Cierre por tercero (§9.2)
  // -------------------------------------------------------------------------

  group('Cierre por tercero', () {
    test('closeSessionByThirdParty cierra con nota obligatoria', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient:
            ApiClient(seedLoader: () async => _seedWithOpenSession()),
      );

      final CashCloseResult result = await repo.closeSessionByThirdParty(
        sessionCode: 'CAJ-001',
        responsibleCode: 'EMP-001',
        countedCash: 850,
        auditNote: 'Cierre de intervención por propietario.',
      );

      expect(result.session.status, CashSessionStatus.cerrada);
      expect(result.difference, 0);
    });

    test('closeSessionByThirdParty lanza auditNoteRequired si nota vacía',
        () async {
      final CashRepository repo = HttpCashRepository(
        apiClient:
            ApiClient(seedLoader: () async => _seedWithOpenSession()),
      );

      await expectLater(
        repo.closeSessionByThirdParty(
          sessionCode: 'CAJ-001',
          responsibleCode: 'EMP-001',
          countedCash: 850,
          auditNote: '   ', // vacía
        ),
        throwsA(
          isA<CashException>().having(
            (CashException e) => e.code,
            'code',
            CashErrorCode.auditNoteRequired,
          ),
        ),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Huérfana — ningún cierre automático (§9.2 R7)
  // -------------------------------------------------------------------------

  group('Sesión huérfana — sin cierre automático', () {
    test('markOrphan cambia estado a huérfana sin alterar el saldo', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient:
            ApiClient(seedLoader: () async => _seedWithOpenSession()),
      );

      final CashSession orphan = await repo.markOrphan('CAJ-001');
      expect(orphan.status, CashSessionStatus.huerfana);
      // El fondo inicial no cambia.
      expect(orphan.initialFund, 500);
    });

    test('markOrphan es idempotente si ya es huérfana', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-040',
                'employeeCode': 'EMP-001',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 100,
                'status': 'huérfana',
                'orphanedAt': _ts,
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );

      final CashSession result = await repo.markOrphan('CAJ-040');
      expect(result.status, CashSessionStatus.huerfana);
    });

    test('recoverOrphan restaura a abierta conservando historial', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-041',
                'employeeCode': 'EMP-001',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 300,
                'status': 'huérfana',
                'orphanedAt': _ts,
                'createdAt': _ts,
              },
            ],
            cashMovements: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'MOVC-041',
                'cashSessionCode': 'CAJ-041',
                'type': 'fondo-inicial',
                'amount': 300,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );

      final CashSession recovered = await repo.recoverOrphan('CAJ-041');
      expect(recovered.status, CashSessionStatus.abierta);

      // Los movimientos deben seguir intactos (historial conservado).
      final List<CashMovement> movements =
          await repo.listMovements('CAJ-041');
      expect(movements, hasLength(1));
    });

    test(
      'escalateOrphan pasa a requiere-intervencion SIN cerrar la caja (R7)',
      () async {
        final CashRepository repo = HttpCashRepository(
          apiClient: ApiClient(
            seedLoader: () async => _buildSeed(
              cashSessions: <Map<String, dynamic>>[
                <String, dynamic>{
                  'code': 'CAJ-050',
                  'employeeCode': 'EMP-001',
                  'branchCode': 'SUC-001',
                  'openedAt': _ts,
                  'initialFund': 200,
                  'status': 'huérfana',
                  'orphanedAt': _ts,
                  'createdAt': _ts,
                },
              ],
            ),
          ),
        );

        final CashSession escalated = await repo.escalateOrphan('CAJ-050');
        // R7: nunca se cierra automáticamente.
        expect(escalated.status, CashSessionStatus.requiereIntervencion);
        expect(escalated.closedAt, isNull);
      },
    );
  });

  // -------------------------------------------------------------------------
  // Movimientos — inmutabilidad y corrección
  // -------------------------------------------------------------------------

  group('Movimientos — inmutabilidad y corrección', () {
    test('addMovement agrega un movimiento y lo lista', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient:
            ApiClient(seedLoader: () async => _seedWithOpenSession()),
      );

      final CashMovement movement = await repo.addMovement(
        sessionCode: 'CAJ-001',
        type: CashMovementType.entradaManual,
        amount: 150,
        reason: 'Ajuste de apertura',
      );

      expect(movement.type, CashMovementType.entradaManual);
      expect(movement.amount, 150);
      expect(movement.affectsPhysicalCash, isTrue);

      final List<CashMovement> all = await repo.listMovements('CAJ-001');
      expect(all.any((CashMovement m) => m.code == movement.code), isTrue);
    });

    test('addMovement lanza sessionNotOpen en sesión cerrada', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-060',
                'employeeCode': 'EMP-001',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 0,
                'status': 'cerrada',
                'closedAt': _ts,
                'expectedCash': 0,
                'countedCash': 0,
                'difference': 0,
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );

      await expectLater(
        repo.addMovement(
          sessionCode: 'CAJ-060',
          type: CashMovementType.entradaManual,
          amount: 100,
        ),
        throwsA(
          isA<CashException>().having(
            (CashException e) => e.code,
            'code',
            CashErrorCode.sessionNotOpen,
          ),
        ),
      );
    });

    test(
      'reverseMovement crea movimiento contrario con referencia al original',
      () async {
        final CashRepository repo = HttpCashRepository(
          apiClient:
              ApiClient(seedLoader: () async => _seedWithOpenSession()),
        );

        final CashMovement reversed = await repo.reverseMovement(
          originalCode: 'MOVC-003', // entrada-manual de 100
          note: 'Entrada registrada por error',
        );

        expect(reversed.type, CashMovementType.contrario);
        expect(reversed.reversesCode, 'MOVC-003');
        expect(reversed.amount, 100);
      },
    );

    test('reverseMovement lanza notFound para movimiento inexistente', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient:
            ApiClient(seedLoader: () async => _seedWithOpenSession()),
      );

      await expectLater(
        repo.reverseMovement(
          originalCode: 'MOVC-999',
          note: 'Error',
        ),
        throwsA(
          isA<CashException>().having(
            (CashException e) => e.code,
            'code',
            CashErrorCode.notFound,
          ),
        ),
      );
    });

    test('listMovements filtra por sesión', () async {
      final CashRepository repo = HttpCashRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            cashSessions: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAJ-070',
                'employeeCode': 'EMP-001',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 0,
                'status': 'abierta',
                'createdAt': _ts,
              },
              <String, dynamic>{
                'code': 'CAJ-071',
                'employeeCode': 'EMP-002',
                'branchCode': 'SUC-001',
                'openedAt': _ts,
                'initialFund': 0,
                'status': 'abierta',
                'createdAt': _ts,
              },
            ],
            cashMovements: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'MOVC-070',
                'cashSessionCode': 'CAJ-070',
                'type': 'entrada-manual',
                'amount': 50,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
              <String, dynamic>{
                'code': 'MOVC-071',
                'cashSessionCode': 'CAJ-071',
                'type': 'entrada-manual',
                'amount': 75,
                'affectsPhysicalCash': true,
                'createdAt': _ts,
              },
            ],
          ),
        ),
      );

      final List<CashMovement> movements =
          await repo.listMovements('CAJ-070');
      expect(movements, hasLength(1));
      expect(movements.first.code, 'MOVC-070');
    });
  });
}
