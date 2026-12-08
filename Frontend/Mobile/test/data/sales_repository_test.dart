// Ticket FL-F1-10 — Repositorio de ventas y operaciones pendientes.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.6, §8.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/sales_repository.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';

// ---------------------------------------------------------------------------
// Semilla mínima
// ---------------------------------------------------------------------------

const String _now = '2026-12-09T10:00:00.000Z';

Map<String, dynamic> _buildSeed({
  List<Map<String, dynamic>>? sales,
  List<Map<String, dynamic>>? pendingSales,
  List<Map<String, dynamic>>? returns,
}) => <String, dynamic>{
  'sales': sales ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'VTA-001',
          'branchCode': 'SUC-001',
          'cashierCode': 'EMP-001',
          'terminalCode': 'TER-001',
          'lines': <Map<String, dynamic>>[
            <String, dynamic>{
              'productCode': 'PROD-001',
              'quantity': 2,
              'unitPrice': 185,
              'unitCost': 90,
              'discount': 0,
              'subtotal': 370,
            },
            <String, dynamic>{
              'productCode': 'PROD-002',
              'quantity': 1,
              'unitPrice': 180,
              'discount': 0,
              'subtotal': 180,
            },
          ],
          'globalDiscount': 0,
          'paymentMethodCode': 'MP-001',
          'total': 550,
          'status': 'confirmada',
          'confirmedAt': _now,
          'createdAt': _now,
        },
        <String, dynamic>{
          'code': 'VTA-002',
          'branchCode': 'SUC-001',
          'cashierCode': 'EMP-001',
          'terminalCode': 'TER-001',
          'lines': <Map<String, dynamic>>[
            <String, dynamic>{
              'productCode': 'PROD-003',
              'quantity': 1,
              'unitPrice': 95,
              'discount': 0,
              'subtotal': 95,
            },
          ],
          'globalDiscount': 0,
          'paymentMethodCode': 'MP-001',
          'total': 95,
          'status': 'cancelada',
          'createdAt': _now,
        },
      ],
  'pending-sales': pendingSales ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'VTA-PEND-001',
          'ownerCode': 'EMP-001',
          'terminalCode': 'TER-001',
          'branchCode': 'SUC-001',
          'lines': <Map<String, dynamic>>[],
          'globalDiscount': 0,
          'total': 0,
          'stage': 'carrito',
          'status': 'recuperable',
          'lastModifiedAt': _now,
        },
      ],
  'returns': returns ?? <Map<String, dynamic>>[],
};

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

CartLine _line(String code, int qty, num price, {num? cost, num discount = 0}) =>
    CartLine(
      productCode: code,
      quantity: qty,
      frozenUnitPrice: price,
      frozenUnitCost: cost,
      discount: discount,
    );

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HttpSalesRepository — contrato', () {
    test('implementa SalesRepository', () {
      final SalesRepository repo = HttpSalesRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
      expect(repo, isA<SalesRepository>());
    });
  });

  // -------------------------------------------------------------------------
  // Ventas
  // -------------------------------------------------------------------------

  group('Ventas — lectura', () {
    late SalesRepository repo;

    setUp(() {
      repo = HttpSalesRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listSales devuelve todas las ventas', () async {
      final List<Sale> all = await repo.listSales();
      expect(all, hasLength(2));
    });

    test('listSales(confirmedOnly: true) filtra solo confirmadas', () async {
      final List<Sale> confirmed = await repo.listSales(confirmedOnly: true);
      expect(confirmed, hasLength(1));
      expect(confirmed.first.status, SaleStatus.confirmada);
    });

    test('getSale devuelve la venta existente', () async {
      final Sale? sale = await repo.getSale('VTA-001');
      expect(sale, isNotNull);
      expect(sale!.total, 550);
      expect(sale.lines, hasLength(2));
    });

    test('getSale devuelve null para código inexistente', () async {
      final Sale? missing = await repo.getSale('VTA-999');
      expect(missing, isNull);
    });
  });

  group('Ventas — creación (precio/costo congelados O8)', () {
    late SalesRepository repo;

    setUp(() {
      repo = HttpSalesRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('createSale persiste la venta con líneas y total calculado', () async {
      final Sale created = await repo.createSale(
        branchCode: 'SUC-001',
        cashierCode: 'EMP-001',
        lines: <CartLine>[
          _line('PROD-001', 2, 185, cost: 90),
          _line('PROD-002', 1, 180),
        ],
        paymentMethodCode: 'MP-001',
      );

      expect(created.status, SaleStatus.confirmada);
      expect(created.total, 550); // 185*2 + 180*1
      expect(created.lines, hasLength(2));

      // Precio y costo congelados en el momento de crear (O8).
      final SaleLine line1 = created.lines
          .firstWhere((SaleLine l) => l.productCode == 'PROD-001');
      expect(line1.unitPrice, 185);
      expect(line1.unitCost, 90);
    });

    test('createSale aplica globalDiscount al total', () async {
      final Sale created = await repo.createSale(
        branchCode: 'SUC-001',
        cashierCode: 'EMP-001',
        lines: <CartLine>[_line('PROD-001', 1, 200)],
        paymentMethodCode: 'MP-001',
        globalDiscount: 20,
      );
      expect(created.total, 180);
    });

    test('createSale lanza emptyLines si no hay líneas', () async {
      await expectLater(
        repo.createSale(
          branchCode: 'SUC-001',
          cashierCode: 'EMP-001',
          lines: <CartLine>[],
          paymentMethodCode: 'MP-001',
        ),
        throwsA(
          isA<SaleException>().having(
            (SaleException e) => e.code,
            'code',
            SaleErrorCode.emptyLines,
          ),
        ),
      );
    });

    test('la venta creada se recupera por getSale', () async {
      final Sale created = await repo.createSale(
        branchCode: 'SUC-001',
        cashierCode: 'EMP-001',
        lines: <CartLine>[_line('PROD-001', 1, 100)],
        paymentMethodCode: 'MP-001',
      );
      final Sale? fetched = await repo.getSale(created.code);
      expect(fetched, isNotNull);
      expect(fetched!.code, created.code);
    });
  });

  group('Ventas — cancelación', () {
    late SalesRepository repo;

    setUp(() {
      repo = HttpSalesRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('cancelSale pone la venta en cancelada', () async {
      final Sale cancelled = await repo.cancelSale('VTA-001');
      expect(cancelled.status, SaleStatus.cancelada);
    });

    test('cancelSale lanza alreadyCancelled si ya está cancelada', () async {
      await expectLater(
        repo.cancelSale('VTA-002'),
        throwsA(
          isA<SaleException>().having(
            (SaleException e) => e.code,
            'code',
            SaleErrorCode.alreadyCancelled,
          ),
        ),
      );
    });

    test('cancelSale lanza notFound para venta inexistente', () async {
      await expectLater(
        repo.cancelSale('VTA-999'),
        throwsA(
          isA<SaleException>().having(
            (SaleException e) => e.code,
            'code',
            SaleErrorCode.notFound,
          ),
        ),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Operaciones pendientes (O2)
  // -------------------------------------------------------------------------

  group('Operaciones pendientes — lectura', () {
    late SalesRepository repo;

    setUp(() {
      repo = HttpSalesRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listPendingOperations devuelve la operación de la semilla', () async {
      final List<PendingSaleOperation> ops =
          await repo.listPendingOperations();
      expect(ops, hasLength(1));
      expect(ops.first.code, 'VTA-PEND-001');
    });

    test('getPendingOperation devuelve la operación activa del terminal', () async {
      final PendingSaleOperation? op =
          await repo.getPendingOperation('TER-001');
      expect(op, isNotNull);
      expect(op!.terminalCode, 'TER-001');
      expect(op.status, PendingSaleStatus.recuperable);
    });

    test('getPendingOperation devuelve null para terminal sin carrito', () async {
      final PendingSaleOperation? op =
          await repo.getPendingOperation('TER-999');
      expect(op, isNull);
    });
  });

  group('Operaciones pendientes — persistencia idempotente (O2)', () {
    late SalesRepository repo;

    setUp(() {
      // Semilla vacía para controlar el estado desde cero.
      repo = HttpSalesRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            pendingSales: <Map<String, dynamic>>[],
          ),
        ),
      );
    });

    test('savePendingOperation crea una nueva operación', () async {
      final PendingSaleOperation saved = await repo.savePendingOperation(
        ownerCode: 'EMP-001',
        terminalCode: 'TER-001',
        branchCode: 'SUC-001',
        lines: <CartLine>[_line('PROD-001', 1, 185, cost: 90)],
      );
      expect(saved.status, PendingSaleStatus.recuperable);
      expect(saved.stage, PendingSaleStage.carrito);
      expect(saved.total, 185);

      // Precio y costo congelados (O8).
      expect(saved.lines.first.unitPrice, 185);
      expect(saved.lines.first.unitCost, 90);
    });

    test('savePendingOperation actualiza la operación existente (idempotencia)', () async {
      // Primera llamada → crea.
      await repo.savePendingOperation(
        ownerCode: 'EMP-001',
        terminalCode: 'TER-001',
        branchCode: 'SUC-001',
        lines: <CartLine>[_line('PROD-001', 1, 185)],
      );

      // Segunda llamada → actualiza la misma.
      final PendingSaleOperation updated = await repo.savePendingOperation(
        ownerCode: 'EMP-001',
        terminalCode: 'TER-001',
        branchCode: 'SUC-001',
        lines: <CartLine>[
          _line('PROD-001', 2, 185),
          _line('PROD-002', 1, 180),
        ],
        stage: PendingSaleStage.preparandoPago,
      );

      expect(updated.lines, hasLength(2));
      expect(updated.total, 550); // 185*2 + 180
      expect(updated.stage, PendingSaleStage.preparandoPago);

      // No debe haber creado una segunda operación.
      final List<PendingSaleOperation> all =
          await repo.listPendingOperations();
      expect(all.where((PendingSaleOperation o) => o.terminalCode == 'TER-001'),
          hasLength(1));
    });

    test('finalizePendingOperation marca la operación como finalizada', () async {
      final PendingSaleOperation op = await repo.savePendingOperation(
        ownerCode: 'EMP-001',
        terminalCode: 'TER-002',
        branchCode: 'SUC-001',
        lines: <CartLine>[_line('PROD-001', 1, 100)],
      );
      final PendingSaleOperation finalized =
          await repo.finalizePendingOperation(op.code);
      expect(finalized.status, PendingSaleStatus.finalizada);

      // Ya no aparece como activa para ese terminal.
      final PendingSaleOperation? active =
          await repo.getPendingOperation('TER-002');
      expect(active, isNull);
    });

    test('cancelPendingOperation marca la operación como cancelada', () async {
      final PendingSaleOperation op = await repo.savePendingOperation(
        ownerCode: 'EMP-001',
        terminalCode: 'TER-003',
        branchCode: 'SUC-001',
        lines: <CartLine>[_line('PROD-001', 1, 100)],
      );
      final PendingSaleOperation cancelled =
          await repo.cancelPendingOperation(op.code);
      expect(cancelled.status, PendingSaleStatus.cancelada);
    });
  });

  // -------------------------------------------------------------------------
  // Devoluciones (§8.2)
  // -------------------------------------------------------------------------

  group('Devoluciones', () {
    late SalesRepository repo;

    setUp(() {
      repo = HttpSalesRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('createReturn registra la devolución y devuelve RefundResult', () async {
      final ReturnResult result = await repo.createReturn(
        originalSaleCode: 'VTA-001',
        lines: <CartLine>[_line('PROD-001', 1, 185, cost: 90)],
        refundMethodCode: 'MP-001',
        createdBy: 'EMP-001',
      );
      expect(result.originalSaleCode, 'VTA-001');
      expect(result.refundAmount, 185);
      expect(result.refundMethodCode, 'MP-001');
    });

    test('createReturn lanza invalidReturn si la venta no está confirmada', () async {
      await expectLater(
        repo.createReturn(
          originalSaleCode: 'VTA-002', // cancelada
          lines: <CartLine>[_line('PROD-003', 1, 95)],
          refundMethodCode: 'MP-001',
        ),
        throwsA(
          isA<SaleException>().having(
            (SaleException e) => e.code,
            'code',
            SaleErrorCode.invalidReturn,
          ),
        ),
      );
    });

    test(
      'createReturn lanza invalidReturn si se devuelven más unidades de las vendidas',
      () async {
        await expectLater(
          repo.createReturn(
            originalSaleCode: 'VTA-001',
            lines: <CartLine>[
              _line('PROD-001', 5, 185), // se vendieron 2
            ],
            refundMethodCode: 'MP-001',
          ),
          throwsA(
            isA<SaleException>().having(
              (SaleException e) => e.code,
              'code',
              SaleErrorCode.invalidReturn,
            ),
          ),
        );
      },
    );

    test(
      'createReturn lanza invalidReturn si el producto no estaba en la venta',
      () async {
        await expectLater(
          repo.createReturn(
            originalSaleCode: 'VTA-001',
            lines: <CartLine>[
              _line('PROD-999', 1, 50), // no existe en VTA-001
            ],
            refundMethodCode: 'MP-001',
          ),
          throwsA(
            isA<SaleException>().having(
              (SaleException e) => e.code,
              'code',
              SaleErrorCode.invalidReturn,
            ),
          ),
        );
      },
    );

    test('createReturn lanza notFound si la venta no existe', () async {
      await expectLater(
        repo.createReturn(
          originalSaleCode: 'VTA-999',
          lines: <CartLine>[_line('PROD-001', 1, 185)],
          refundMethodCode: 'MP-001',
        ),
        throwsA(
          isA<SaleException>().having(
            (SaleException e) => e.code,
            'code',
            SaleErrorCode.notFound,
          ),
        ),
      );
    });

    test('listReturns filtra por venta original', () async {
      await repo.createReturn(
        originalSaleCode: 'VTA-001',
        lines: <CartLine>[_line('PROD-001', 1, 185)],
        refundMethodCode: 'MP-001',
      );
      final List<ReturnResult> returns =
          await repo.listReturns(originalSaleCode: 'VTA-001');
      expect(returns, hasLength(1));
      expect(returns.first.originalSaleCode, 'VTA-001');
    });
  });
}
