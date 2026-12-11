// Ticket FL-F5-04 — Caja huérfana R1-R7.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/domain/usecases/orphan_cash_policy.dart';

CashSession _session({
  required String openedAt,
  CashSessionStatus status = CashSessionStatus.abierta,
}) =>
    CashSession(
      code: 'CAJ-001',
      employeeCode: 'EMP-003',
      branchCode: 'SUC-001',
      openedAt: openedAt,
      initialFund: 500,
      status: status,
      createdAt: openedAt,
    );

void main() {
  const policy = OrphanCashPolicy();

  group('OrphanCashPolicy', () {
    test('sin alerta antes de 2h', () {
      expect(policy.levelForHours(1), OrphanCashLevel.none);
      expect(
        policy.levelForAge(const Duration(hours: 1, minutes: 59)),
        OrphanCashLevel.none,
      );
    });

    test('alerta 2h en el umbral', () {
      expect(policy.levelForHours(2), OrphanCashLevel.warning2h);
      expect(
        policy.levelForAge(const Duration(hours: 2)),
        OrphanCashLevel.warning2h,
      );
      expect(
        policy.levelForAge(const Duration(hours: 23, minutes: 59)),
        OrphanCashLevel.warning2h,
      );
    });

    test('alerta 24h en el umbral', () {
      expect(policy.levelForHours(24), OrphanCashLevel.warning24h);
      expect(
        policy.levelForAge(const Duration(hours: 24)),
        OrphanCashLevel.warning24h,
      );
      expect(
        policy.levelForAge(const Duration(hours: 47, minutes: 59)),
        OrphanCashLevel.warning24h,
      );
    });

    test('alerta 48h en el umbral', () {
      expect(policy.levelForHours(48), OrphanCashLevel.warning48h);
      expect(
        policy.levelForAge(const Duration(hours: 49)),
        OrphanCashLevel.warning48h,
      );
    });

    test('sesión abierta antigua es huérfana; cerrada o futura no', () {
      final now = DateTime.utc(2026, 12, 11, 12);
      expect(
        policy.levelForSession(
          _session(openedAt: '2026-12-11T09:00:00.000Z'),
          now,
        ),
        OrphanCashLevel.warning2h,
      );
      expect(
        policy.levelForSession(
          _session(
            openedAt: '2026-12-09T08:00:00.000Z',
            status: CashSessionStatus.cerrada,
          ),
          now,
        ),
        OrphanCashLevel.none,
      );
      expect(policy.levelForSession(null, now), OrphanCashLevel.none);
      expect(
        policy.levelForSession(
          _session(openedAt: '2026-12-11T13:00:00.000Z'),
          now,
        ),
        OrphanCashLevel.none,
      );
    });

    test('nunca cierre automático', () {
      expect(policy.shouldAutoClose(), isFalse);
    });

    test('3 acciones disponibles para AUTH-14', () {
      expect(
        policy.availableActions(),
        containsAll(<OrphanCashAction>[
          OrphanCashAction.continuar,
          OrphanCashAction.cerrarPorTercero,
          OrphanCashAction.reportar,
        ]),
      );
      expect(policy.availableActions(), hasLength(3));
    });

    test('mensajes por nivel', () {
      expect(policy.messageForLevel(OrphanCashLevel.none), isNull);
      expect(
        policy.messageForLevel(OrphanCashLevel.warning2h),
        contains('2 horas'),
      );
      expect(
        policy.messageForLevel(OrphanCashLevel.warning24h),
        contains('24 horas'),
      );
      expect(
        policy.messageForLevel(OrphanCashLevel.warning48h),
        contains('48 horas'),
      );
    });
  });
}
