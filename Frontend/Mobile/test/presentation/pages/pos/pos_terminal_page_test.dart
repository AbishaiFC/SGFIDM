// Ticket FL-F4-09 — POS-01 Terminal de venta.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/data/repositories/sales_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/pages/pos/pos_terminal_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

const Product _coca = Product(
  code: 'PROD-001',
  name: 'Coca-Cola',
  barcode: '7501',
  salePrice: 25,
  acquisitionCost: 18,
  stock: 10,
  stockState: 'ok',
  activo: true,
  createdAt: '2026-12-07T09:00:00.000Z',
);

class _FakeAuth extends HttpAuthRepository {
  _FakeAuth({this.branchCode = 'SUC-001'}) : super(apiClient: ApiClient());

  final String branchCode;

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
  Future<Session?> getCurrentSession() async => Session(
        id: 'SES-TEST',
        accountCode: 'EMP-003',
        roleCode: 'ROL-OWNER',
        activeBranchCode: branchCode,
        terminalCode: 'POS-001',
        startedAt: '2026-12-11T00:00:00.000Z',
        expiresAt: '2026-12-12T00:00:00.000Z',
        lastActivityAt: '2026-12-11T00:00:00.000Z',
        status: SessionStatus.active,
      );
}

class _FakeSales extends HttpSalesRepository {
  _FakeSales() : super(apiClient: ApiClient());

  bool fail = false;
  int createCalls = 0;
  String? branchCode;
  String? cashierCode;
  List<CartLine>? lines;

  @override
  Future<Sale> createSale({
    required String branchCode,
    required String cashierCode,
    required List<CartLine> lines,
    required String paymentMethodCode,
    num globalDiscount = 0,
    String? terminalCode,
    String? customerName,
  }) async {
    createCalls++;
    this.branchCode = branchCode;
    this.cashierCode = cashierCode;
    this.lines = lines;
    if (fail) throw Exception('fallo al vender');
    final total = lines.fold<num>(0, (acc, l) => acc + l.subtotal) - globalDiscount;
    return Sale(
      code: 'VTA-001',
      branchCode: branchCode,
      cashierCode: cashierCode,
      lines: lines.map((l) => l.toSaleLine()).toList(),
      globalDiscount: globalDiscount,
      paymentMethodCode: paymentMethodCode,
      total: total,
      status: SaleStatus.confirmada,
      createdAt: '2026-12-11T10:00:00.000Z',
    );
  }
}

class _FakeCash extends HttpCashRepository {
  _FakeCash(this.hasOpen) : super(apiClient: ApiClient());

  final bool hasOpen;

  @override
  Future<CashSession?> getOpenSession(String employeeCode) async {
    if (!hasOpen) return null;
    return CashSession(
      code: 'CAJ-001',
      employeeCode: employeeCode,
      branchCode: 'SUC-001',
      openedAt: '2026-12-11T08:00:00.000Z',
      initialFund: 500,
      status: CashSessionStatus.abierta,
      createdAt: '2026-12-11T08:00:00.000Z',
    );
  }
}

class _FakeProducts extends HttpProductsRepository {
  _FakeProducts() : super(apiClient: ApiClient());

  @override
  Future<List<Product>> listProducts({bool activeOnly = false}) async =>
      const <Product>[_coca];

  @override
  Future<Product?> getProductByBarcode(String barcode) async =>
      barcode == _coca.barcode ? _coca : null;
}

class _FakeBusiness extends HttpBusinessRepository {
  _FakeBusiness() : super(apiClient: ApiClient());

  @override
  Future<Business> getBusiness() async => const Business(
        code: 'BIZ-001',
        name: 'Mi Negocio',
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

  @override
  Future<List<PaymentMethod>> listPaymentMethods(
          {bool activeOnly = false}) async =>
      const <PaymentMethod>[
        PaymentMethod(
          code: 'EFE',
          name: 'Efectivo',
          isCash: true,
          affectsCash: true,
          globalEnabled: true,
          activo: true,
          createdAt: '2026-12-07T09:00:00.000Z',
        ),
      ];
}

Widget _wiredApp({
  required _FakeSales sales,
  required bool hasOpenCash,
  String branchCode = 'SUC-001',
}) =>
    ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth(branchCode: branchCode)),
        shellBusinessProvider.overrideWithValue(_FakeBusiness()),
        salesRepositoryProvider.overrideWithValue(sales),
        cashRepositoryProvider.overrideWithValue(_FakeCash(hasOpenCash)),
        productsRepositoryProvider.overrideWithValue(_FakeProducts()),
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
        routerConfig: createAppRouter(initialLocation: '/pos'),
      ),
    );

void main() {
  testWidgets('PosTerminalPage renderiza carrito vacío', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PosTerminalPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Carrito vacío'), findsOneWidget);
    expect(find.text('Total: 0.00'), findsOneWidget);
  });

  testWidgets('PosTerminalPage renderiza items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PosTerminalPage(
          cartItems: [
            PosCartItem(name: 'Producto A', price: '\$10', quantity: 2),
          ],
          total: '20.00',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Producto A'), findsOneWidget);
    expect(find.text('Total: 20.00'), findsOneWidget);
  });

  testWidgets('PosTerminalPage botones escanear y cobrar', (WidgetTester tester) async {
    var scanCalled = false;
    var checkoutCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PosTerminalPage(
          onScan: () => scanCalled = true,
          onCheckout: () => checkoutCalled = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Escanear'));
    await tester.pumpAndSettle();
    expect(scanCalled, isTrue);

    await tester.tap(find.text('Cobrar'));
    await tester.pumpAndSettle();
    expect(checkoutCalled, isTrue);
  });

  group('cableado con PosViewModel', () {
    testWidgets('agrega, cobra con caja abierta y auto-cierra a los 3 s',
        (tester) async {
      final sales = _FakeSales();
      await tester.pumpWidget(_wiredApp(sales: sales, hasOpenCash: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar producto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coca-Cola'));
      await tester.pumpAndSettle();

      expect(find.text('Coca-Cola'), findsOneWidget);
      expect(find.text('Total: 25.00'), findsOneWidget);

      await tester.tap(find.text('Cobrar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(sales.branchCode, 'SUC-001');
      expect(sales.cashierCode, 'EMP-003');
      expect(sales.lines, hasLength(1));
      expect(find.text('Venta confirmada'), findsOneWidget);
      expect(find.textContaining('Mi Negocio'), findsOneWidget);
      expect(find.textContaining('1 x Coca-Cola'), findsOneWidget);
      expect(find.textContaining('No válido como factura'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Venta confirmada'), findsNothing);
      expect(find.text('Carrito vacío'), findsOneWidget);
      expect(sales.createCalls, 1);
    });

    testWidgets('«Imprimir comprobante» omite el autocierre sin doble cobro',
        (tester) async {
      final sales = _FakeSales();
      await tester.pumpWidget(_wiredApp(sales: sales, hasOpenCash: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar producto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coca-Cola'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Venta confirmada'), findsOneWidget);
      await tester.tap(find.text('Imprimir comprobante'));
      await tester.pumpAndSettle();

      expect(find.text('Venta confirmada'), findsNothing);
      expect(find.text('Carrito vacío'), findsOneWidget);
      expect(sales.createCalls, 1);
    });

    testWidgets('tap fuera de la confirmación omite el autocierre',
        (tester) async {
      final sales = _FakeSales();
      await tester.pumpWidget(_wiredApp(sales: sales, hasOpenCash: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar producto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coca-Cola'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Venta confirmada'), findsOneWidget);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();

      expect(find.text('Venta confirmada'), findsNothing);
      expect(sales.createCalls, 1);
    });

    testWidgets('sin caja abierta no permite vender', (tester) async {
      await tester.pumpWidget(
        _wiredApp(sales: _FakeSales(), hasOpenCash: false),
      );
      await tester.pumpAndSettle();

      expect(find.text('Abre una caja para vender'), findsOneWidget);
      expect(find.byType(PosTerminalPage), findsNothing);
    });

    testWidgets('fallo al cobrar muestra error y conserva el carrito',
        (tester) async {
      final sales = _FakeSales()..fail = true;
      await tester.pumpWidget(_wiredApp(sales: sales, hasOpenCash: true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar producto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coca-Cola'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cobrar'));
      await tester.pumpAndSettle();

      expect(
        find.text('No se pudo completar la venta. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(find.text('Coca-Cola'), findsOneWidget);
    });

    testWidgets('escaneo manual por código agrega el producto', (tester) async {
      await tester.pumpWidget(
        _wiredApp(sales: _FakeSales(), hasOpenCash: true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Escanear'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), _coca.barcode!);
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();

      expect(find.text('Coca-Cola'), findsOneWidget);
      expect(find.text('Total: 25.00'), findsOneWidget);
    });

    testWidgets('código inexistente muestra error sin agregar', (tester) async {
      await tester.pumpWidget(
        _wiredApp(sales: _FakeSales(), hasOpenCash: true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Escanear'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '0000');
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Producto no encontrado para el código'),
        findsOneWidget,
      );
      expect(find.text('Carrito vacío'), findsOneWidget);
    });

    testWidgets('sin sucursal muestra el estado bloqueante T39',
        (tester) async {
      await tester.pumpWidget(
        _wiredApp(sales: _FakeSales(), hasOpenCash: true, branchCode: ''),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sin sucursal asignada'), findsOneWidget);
      expect(find.byType(PosTerminalPage), findsNothing);
    });

    testWidgets('cobrar con carrito vacío muestra error', (tester) async {
      await tester.pumpWidget(
        _wiredApp(sales: _FakeSales(), hasOpenCash: true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cobrar'));
      await tester.pumpAndSettle();

      expect(find.text('Agrega productos al carrito'), findsOneWidget);
    });
  });
}
