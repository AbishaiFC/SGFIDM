// Ticket FL-F4-08 — INV-01 Existencias generales.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/inventory/inventory_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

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

class _FakeProducts implements ProductsRepository {
  _FakeProducts(this._items);

  final List<Product> _items;

  @override
  Future<List<Product>> listProducts({bool activeOnly = false}) async =>
      activeOnly ? _items.where((p) => p.activo).toList() : _items;

  @override
  Future<Product?> getProduct(ProductCode code) => throw UnimplementedError();
  @override
  Future<Product?> getProductByBarcode(String barcode) =>
      throw UnimplementedError();
  @override
  Future<Product> createProduct({
    required String name,
    required num salePrice,
    required int stock,
    String? barcode,
    CategoryCode? categoryCode,
    String? description,
    String? unitOfMeasure,
    String? imageUrl,
    num? acquisitionCost,
    int? minimumStock,
  }) =>
      throw UnimplementedError();
  @override
  Future<Product> updateProduct(ProductCode code, Map<String, dynamic> changes) =>
      throw UnimplementedError();
  @override
  Future<Product> archiveProduct(ProductCode code) =>
      throw UnimplementedError();
  @override
  Future<List<ProductCategory>> listCategories({bool activeOnly = false}) =>
      throw UnimplementedError();
  @override
  Future<ProductCategory?> getCategory(CategoryCode code) =>
      throw UnimplementedError();
  @override
  Future<ProductCategory> createCategory({
    required String name,
    String? description,
  }) =>
      throw UnimplementedError();
  @override
  Future<ProductCategory> updateCategory(
    CategoryCode code,
    Map<String, dynamic> changes,
  ) =>
      throw UnimplementedError();
  @override
  Future<ProductCategory> archiveCategory(CategoryCode code) =>
      throw UnimplementedError();
}

const List<Product> _items = <Product>[
  Product(
    code: 'PROD-001',
    name: 'Coca-Cola',
    salePrice: 25,
    stock: 2,
    minimumStock: 5,
    stockState: 'low',
    activo: true,
    createdAt: '2026-12-07T09:00:00.000Z',
  ),
  Product(
    code: 'PROD-002',
    name: 'Sabritas',
    salePrice: 20,
    stock: 40,
    minimumStock: 5,
    stockState: 'ok',
    activo: true,
    createdAt: '2026-12-07T09:00:00.000Z',
  ),
  Product(
    code: 'PROD-003',
    name: 'Archivado',
    salePrice: 10,
    stock: 9,
    stockState: 'ok',
    activo: false,
    createdAt: '2026-12-07T09:00:00.000Z',
  ),
];

Widget _wiredApp(_FakeProducts repo, {String branchCode = 'SUC-001'}) =>
    ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth(branchCode: branchCode)),
        productsRepositoryProvider.overrideWithValue(repo),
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
        routerConfig: createAppRouter(initialLocation: '/inventory'),
      ),
    );

void main() {
  testWidgets('InventoryPage renderiza existencias', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: InventoryPage(
          items: [
            InventoryItem(productName: 'Producto A', stock: 10),
            InventoryItem(productName: 'Producto B', stock: 2, lowStock: true),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Producto A'), findsOneWidget);
    expect(find.text('Stock: 10'), findsOneWidget);
    expect(find.text('Producto B'), findsOneWidget);
  });

  testWidgets('InventoryPage muestra sin existencias', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: InventoryPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin existencias'), findsOneWidget);
  });

  group('cableado desde el repositorio', () {
    testWidgets('muestra stock real, alerta baja y excluye archivados',
        (tester) async {
      await tester.pumpWidget(_wiredApp(_FakeProducts(_items)));
      await tester.pumpAndSettle();

      expect(find.text('Coca-Cola'), findsOneWidget);
      expect(find.text('Stock: 2'), findsOneWidget);
      expect(find.byIcon(Icons.warning), findsOneWidget);
      expect(find.text('Sabritas'), findsOneWidget);
      expect(find.text('Archivado'), findsNothing);
    });

    testWidgets('sin productos muestra estado vacío', (tester) async {
      await tester.pumpWidget(_wiredApp(_FakeProducts(const <Product>[])));
      await tester.pumpAndSettle();

      expect(find.text('Sin existencias'), findsOneWidget);
    });

    testWidgets('sin sucursal muestra el estado bloqueante T39', (tester) async {
      await tester.pumpWidget(
        _wiredApp(_FakeProducts(_items), branchCode: ''),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sin sucursal asignada'), findsOneWidget);
      expect(
        find.text(
          'Sin sucursal asignada. Contacta al Administrador para que '
          'configure tu acceso operativo',
        ),
        findsOneWidget,
      );
      expect(find.byType(InventoryPage), findsNothing);
    });

    testWidgets('error muestra reintento visible', (tester) async {
      final failing = Completer<List<InventoryItem>>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            shellAuthProvider.overrideWithValue(_FakeAuth()),
            inventoryItemsProvider.overrideWith((ref) => failing.future),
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
            routerConfig: createAppRouter(initialLocation: '/inventory'),
          ),
        ),
      );
      await tester.pump();
      failing.completeError(StateError('sin conexión'));
      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar los datos.'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });
}
