// Ticket FL-F4-06 — PROD-01 Catálogo de productos.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/products/products_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/products_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class _FakeAuth implements AuthRepository {

  @override
  Future<void> verifyEmail({required String token}) async {}

  @override
  Future<void> resendVerification(String email) async {}
  @override
  Future<LoginResult> login({required String email, required String password}) =>
      throw UnimplementedError();
  @override
  Future<LoginResult> loginEmployee({
    required String code,
    required String password,
  }) =>
      throw UnimplementedError();
  @override
  Future<LoginResult> verifyOtp({required String code, required String otp}) =>
      throw UnimplementedError();
  @override
  Future<Account> createAccount({
    required String name,
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> recoveryAccount(String email) => throw UnimplementedError();
  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> logout() => throw UnimplementedError();
  @override
  Future<AuthUser?> getCurrentUser() async => null;
  @override
  Future<Session?> getCurrentSession() async => null;
  @override
  Future<bool> isAuthenticated() async => false;
}

class _FakeSession extends SessionViewModel {
  _FakeSession(this._costs) : super(_FakeAuth());

  final bool _costs;

  @override
  bool get showCosts => _costs;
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

const List<Product> _catalog = <Product>[
  Product(
    code: 'PROD-001',
    name: 'Coca-Cola',
    salePrice: 25,
    acquisitionCost: 18,
    stock: 10,
    stockState: 'ok',
    activo: true,
    createdAt: '2026-12-07T09:00:00.000Z',
  ),
  Product(
    code: 'PROD-002',
    name: 'Sabritas',
    salePrice: 20,
    acquisitionCost: 12,
    stock: 5,
    stockState: 'ok',
    activo: true,
    createdAt: '2026-12-07T09:00:00.000Z',
  ),
];

Widget _wiredApp(List<Product> items, {required bool showCosts}) =>
    ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth()),
        productsViewModelProvider.overrideWithValue(
          ProductsViewModel(_FakeProducts(items), _FakeSession(showCosts)),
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
        routerConfig: createAppRouter(initialLocation: '/products'),
      ),
    );

void main() {
  testWidgets('ProductsPage renderiza lista de productos', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProductsPage(
          products: [
            ProductItem(name: 'Producto A', price: '\$10', code: 'P001'),
            ProductItem(name: 'Producto B', price: '\$20'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Producto A'), findsOneWidget);
    expect(find.text('Producto B'), findsOneWidget);
    expect(find.text('\$10'), findsOneWidget);
  });

  testWidgets('ProductsPage muestra sin productos', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProductsPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin productos'), findsOneWidget);
  });

  group('cableado con ProductsViewModel', () {
    testWidgets('lista del repositorio con costo si hay permiso', (tester) async {
      await tester.pumpWidget(_wiredApp(_catalog, showCosts: true));
      await tester.pumpAndSettle();

      expect(find.text('Coca-Cola'), findsOneWidget);
      expect(find.text(r'$25 · costo $18'), findsOneWidget);
      expect(find.text('PROD-001'), findsOneWidget);
    });

    testWidgets('sin permiso de costos solo muestra precio', (tester) async {
      await tester.pumpWidget(_wiredApp(_catalog, showCosts: false));
      await tester.pumpAndSettle();

      expect(find.text(r'$25'), findsOneWidget);
      expect(find.textContaining('costo'), findsNothing);
    });

    testWidgets('la búsqueda filtra la lista del VM', (tester) async {
      await tester.pumpWidget(_wiredApp(_catalog, showCosts: false));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'sabritas');
      await tester.pumpAndSettle();

      expect(find.text('Coca-Cola'), findsNothing);
      expect(find.text('Sabritas'), findsOneWidget);
    });

    testWidgets('catálogo vacío muestra estado vacío', (tester) async {
      await tester.pumpWidget(_wiredApp(const <Product>[], showCosts: false));
      await tester.pumpAndSettle();

      expect(find.text('Sin productos'), findsOneWidget);
    });
  });
}
