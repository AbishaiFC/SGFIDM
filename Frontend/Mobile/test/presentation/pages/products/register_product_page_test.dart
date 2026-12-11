// Ticket FL-F4-07 — PROD-02 Registrar producto.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/products/products_page.dart';
import 'package:sgfidm_mobile/presentation/pages/products/register_product_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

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

class _FakeProducts implements ProductsRepository {
  bool fail = false;
  int createCalls = 0;
  String? createdName;
  num? createdPrice;
  int? createdStock;
  final List<Product> _items = <Product>[];

  @override
  Future<List<Product>> listProducts({bool activeOnly = false}) async =>
      List<Product>.of(_items);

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
  }) async {
    createCalls++;
    createdName = name;
    createdPrice = salePrice;
    createdStock = stock;
    if (fail) throw Exception('fallo al crear');
    final product = Product(
      code: 'PROD-XXX',
      name: name,
      salePrice: salePrice,
      stock: stock,
      stockState: 'ok',
      activo: true,
      createdAt: '2026-12-11T00:00:00.000Z',
    );
    _items.add(product);
    return product;
  }

  @override
  Future<Product?> getProduct(ProductCode code) => throw UnimplementedError();
  @override
  Future<Product?> getProductByBarcode(String barcode) =>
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

Widget _wiredApp(_FakeProducts repo) => ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(_FakeAuth()),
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
        routerConfig: createAppRouter(initialLocation: '/products/registrar'),
      ),
    );

void main() {
  testWidgets('RegisterProductPage renderiza campos y botón', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegisterProductPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Registrar producto'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
  });

  testWidgets('RegisterProductPage llama onSave', (WidgetTester tester) async {
    String? savedName;
    String? savedPrice;
    await tester.pumpWidget(
      MaterialApp(
        home: RegisterProductPage(
          onSave: (name, price) async {
            savedName = name;
            savedPrice = price;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Producto X');
    await tester.enterText(find.byType(TextField).last, '50');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(savedName, 'Producto X');
    expect(savedPrice, '50');
  });

  group('cableado con ProductsRepository', () {
    testWidgets('alta con stock 0 y navegación al catálogo', (tester) async {
      final repo = _FakeProducts();
      await tester.pumpWidget(_wiredApp(repo));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Coca-Cola');
      await tester.enterText(find.byType(TextField).last, '25');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(repo.createCalls, 1);
      expect(repo.createdName, 'Coca-Cola');
      expect(repo.createdPrice, 25);
      expect(repo.createdStock, 0);
      expect(find.byType(ProductsPage), findsOneWidget);
      expect(find.text('Coca-Cola'), findsOneWidget);
    });

    testWidgets('fallo del repositorio muestra error sin navegar', (tester) async {
      final repo = _FakeProducts()..fail = true;
      await tester.pumpWidget(_wiredApp(repo));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Coca-Cola');
      await tester.enterText(find.byType(TextField).last, '25');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterProductPage), findsOneWidget);
      expect(
        find.text('No se pudo guardar el producto. Inténtalo de nuevo.'),
        findsOneWidget,
      );
    });

    testWidgets('precio inválido no llama al repositorio', (tester) async {
      final repo = _FakeProducts();
      await tester.pumpWidget(_wiredApp(repo));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Coca-Cola');
      await tester.enterText(find.byType(TextField).last, 'abc');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(repo.createCalls, 0);
      expect(find.byType(RegisterProductPage), findsOneWidget);
    });
  });
}
