import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';

Map<String, dynamic> _seed() =>
    json.decode(File('assets/data/seed.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> _first(Map<String, dynamic> seed, String resource) =>
    (seed[resource] as List<dynamic>).first as Map<String, dynamic>;

void main() {
  test('InventoryMovement es inmutable conceptualmente y conserva los datos de la semilla', () {
    final Map<String, dynamic> seed = _seed();
    final InventoryMovement movement = InventoryMovement.fromJson(
      _first(seed, 'inventory-movements'),
    );
    final InventoryMovement automaticMovement = InventoryMovement.fromJson(
      (seed['inventory-movements'] as List<dynamic>)[1] as Map<String, dynamic>,
    );

    expect(movement.type, InventoryMovementType.entrada);
    expect(movement.quantity, 24);
    expect(automaticMovement.type, InventoryMovementType.venta);
    expect(automaticMovement.automatic, isTrue);
    expect(
      InventoryMovement.fromJson(automaticMovement.toJson()).referenceCode,
      'VTA-1043',
    );

    final InventoryMovement physicalCount = InventoryMovement.fromJson(
      <String, dynamic>{
        ...movement.toJson(),
        'type': 'conteo-fisico',
        'quantity': -2,
      },
    );
    expect(physicalCount.type, InventoryMovementType.conteoFisico);
    expect(physicalCount.toJson()['type'], 'conteo-fisico');
  });

  test(
    'Transfer conserva estados wire y cantidades de recepción opcionales',
    () {
      final Map<String, dynamic> json = _first(_seed(), 'transfers');
      final Transfer transfer = Transfer.fromJson(json);

      expect(transfer.status, TransferStatus.enTransito);
      expect(
        Transfer.fromJson(transfer.toJson()).status,
        TransferStatus.enTransito,
      );
      expect(transfer.toJson()['status'], 'en-transito');

      final Transfer received = Transfer.fromJson(<String, dynamic>{
        ...json,
        'status': 'recibida',
        'receivedQuantity': 9,
        'receivedAt': '2026-12-07T10:00:00.000Z',
      });
      expect(received.receivedQuantity, 9);
      expect(received.toJson()['receivedQuantity'], 9);
    },
  );

  test('Sale congela líneas y conserva estado e idempotencia', () {
    final Sale sale = Sale.fromJson(_first(_seed(), 'sales'));

    expect(sale.status, SaleStatus.confirmada);
    expect(sale.lines, hasLength(3));
    expect(sale.lines.first.unitPrice, 185);
    expect(Sale.fromJson(sale.toJson()).total, 774);

    final Sale pendingReconciliation = Sale.fromJson(<String, dynamic>{
      ...sale.toJson(),
      'status': 'pendiente-conciliacion',
      'paymentTransactionId': 'txn-1',
    });
    expect(pendingReconciliation.status, SaleStatus.pendienteConciliacion);
    expect(pendingReconciliation.paymentTransactionId, 'txn-1');
    expect(pendingReconciliation.toJson()['status'], 'pendiente-conciliacion');
  });

  test('PendingSaleOperation vive aparte de la venta y retiene su etapa', () {
    final PendingSaleOperation operation = PendingSaleOperation.fromJson(
      _first(_seed(), 'pending-sales'),
    );

    expect(operation.status, PendingSaleStatus.recuperable);
    expect(operation.stage, PendingSaleStage.carrito);
    expect(
      PendingSaleOperation.fromJson(operation.toJson()).code,
      'VTA-PEND-0042',
    );

    final PendingSaleOperation processing = PendingSaleOperation.fromJson(
      <String, dynamic>{
        ...operation.toJson(),
        'stage': 'pago-en-procesamiento',
        'status': 'conciliacion',
      },
    );
    expect(processing.stage, PendingSaleStage.pagoEnProcesamiento);
    expect(processing.status, PendingSaleStatus.conciliacion);
    expect(processing.toJson()['stage'], 'pago-en-procesamiento');
  });

  test('CashSession retiene caja huérfana sin cierre automático', () {
    final CashSession session = CashSession.fromJson(
      _first(_seed(), 'cash-sessions'),
    );

    expect(session.status, CashSessionStatus.huerfana);
    expect(session.closedAt, isNull);
    expect(
      CashSession.fromJson(session.toJson()).status,
      CashSessionStatus.huerfana,
    );
    expect(session.toJson()['status'], 'huérfana');

    final CashSession intervention = CashSession.fromJson(<String, dynamic>{
      ...session.toJson(),
      'status': 'requiere-intervencion',
    });
    expect(intervention.status, CashSessionStatus.requiereIntervencion);
    expect(intervention.closedAt, isNull);
  });

  test('CashMovement diferencia efectivo físico y soporta reversos', () {
    final CashMovement movement = CashMovement.fromJson(
      _first(_seed(), 'cash-movements'),
    );
    expect(movement.type, CashMovementType.fondoInicial);
    expect(movement.affectsPhysicalCash, isTrue);
    expect(CashMovement.fromJson(movement.toJson()).amount, 500);

    final CashMovement cardSale = CashMovement.fromJson(<String, dynamic>{
      ...movement.toJson(),
      'type': 'venta-efectivo',
      'amount': 100,
      'affectsPhysicalCash': false,
      'reversesCode': 'MOVC-000',
    });
    expect(cardSale.affectsPhysicalCash, isFalse);
    expect(cardSale.reversesCode, 'MOVC-000');
  });

  test('CashAudit requiere responsable, motivo y arqueo', () {
    const CashAudit audit = CashAudit(
      cashSessionCode: 'CAJ-002',
      responsibleCode: 'EMP-003',
      ownerEmployeeCode: 'EMP-004',
      reason: 'Cierre por tercero',
      expectedCash: 1274,
      countedCash: 1270,
      difference: -4,
      auditedAt: '2026-12-07T10:00:00.000Z',
    );

    final CashAudit restored = CashAudit.fromJson(audit.toJson());
    expect(restored.responsibleCode, 'EMP-003');
    expect(restored.reason, 'Cierre por tercero');
    expect(restored.difference, -4);
  });

  test('Income y Expense conservan los vínculos opcionales de caja', () {
    final Map<String, dynamic> seed = _seed();
    final Income income = Income.fromJson(_first(seed, 'incomes'));
    final Expense expense = Expense.fromJson(_first(seed, 'expenses'));

    expect(income.exceptional, isTrue);
    expect(Income.fromJson(income.toJson()).amount, 1200);
    expect(expense.linkedToCash, isFalse);
    expect(expense.cashSessionCode, isNull);
    expect(Expense.fromJson(expense.toJson()).categoryCode, 'CATF-001');
  });

  test(
    'FinanceSummary mantiene ingreso comercial separado del flujo de caja (T9)',
    () {
      const FinanceSummary summary = FinanceSummary(
        commercialIncome: 1200,
        cogs: 400,
        grossProfit: 800,
        grossProfitEstimated: false,
        netProfit: 150,
        cashFlow: 900,
      );

      final FinanceSummary restored = FinanceSummary.fromJson(summary.toJson());
      expect(restored.commercialIncome, 1200);
      expect(restored.cashFlow, 900);
      expect(restored.commercialIncome, isNot(restored.cashFlow));
    },
  );

  test('Estados desconocidos fallan explícitamente al deserializar', () {
    final Map<String, dynamic> json = _first(_seed(), 'transfers');
    expect(
      () =>
          Transfer.fromJson(<String, dynamic>{...json, 'status': 'en-espera'}),
      throwsFormatException,
    );
  });
}
