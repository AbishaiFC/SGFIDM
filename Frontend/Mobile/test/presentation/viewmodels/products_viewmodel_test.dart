// Ticket FL-F1-19 — ViewModel de productos.
// Refs: Docs/01-Specs/Specs_v2.3.md §6.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/products_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class MockAuthRepository implements AuthRepository {

  @override
  Future<void> verifyEmail({required String token}) async {}

  @override
  Future<void> resendVerification(String email) async {}
  MockAuthRepository({this.user, this.session});

  final AuthUser? user;
  final Session? session;

  @override
  Future<LoginResult> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> loginEmployee(
      {required String code, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> verifyOtp({required String code, required String otp}) =>
      throw UnimplementedError();

  @override
  Future<Account> createAccount(
      {required String name,
      required String email,
      required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> recoveryAccount(String email) => throw UnimplementedError();

  @override
  Future<void> resetPassword(
      {required String token, required String newPassword}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthUser?> getCurrentUser() async => user;

  @override
  Future<Session?> getCurrentSession() async => session;

  @override
  Future<bool> isAuthenticated() async =>
      session != null && session!.isActive;
}

class MockProductsRepository implements ProductsRepository {
  MockProductsRepository({this.products = const []});

  final List<Product> products;

  final List<ProductCode> getProductCalls = <ProductCode>[];
  final List<String> getProductByBarcodeCalls = <String>[];

  @override
  Future<List<Product>> listProducts({bool activeOnly = false}) async {
    if (activeOnly) {
      return products.where((Product p) => p.activo).toList();
    }
    return products;
  }

  @override
  Future<Product?> getProduct(ProductCode code) async {
    getProductCalls.add(code);
    for (final p in products) {
      if (p.code == code) return p;
    }
    return null;
  }

  @override
  Future<Product?> getProductByBarcode(String barcode) async {
    getProductByBarcodeCalls.add(barcode);
    for (final p in products) {
      if (p.barcode == barcode) return p;
    }
    return null;
  }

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
    throw UnimplementedError();
  }

  @override
  Future<Product> updateProduct(ProductCode code, Map<String, dynamic> changes) async {
    throw UnimplementedError();
  }

  @override
  Future<Product> archiveProduct(ProductCode code) async {
    throw UnimplementedError();
  }

  @override
  Future<List<ProductCategory>> listCategories({bool activeOnly = false}) async {
    throw UnimplementedError();
  }

  @override
  Future<ProductCategory?> getCategory(CategoryCode code) async {
    throw UnimplementedError();
  }

  @override
  Future<ProductCategory> createCategory({
    required String name,
    String? description,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ProductCategory> updateCategory(
    CategoryCode code,
    Map<String, dynamic> changes,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<ProductCategory> archiveCategory(CategoryCode code) async {
    throw UnimplementedError();
  }
}

Product _product({
  required ProductCode code,
  required String name,
  CategoryCode? categoryCode,
  required bool activo,
  String? barcode,
}) =>
    Product(
      code: code,
      name: name,
      barcode: barcode,
      categoryCode: categoryCode,
      salePrice: 10,
      stock: 100,
      stockState: StockStates.conStock,
      activo: activo,
      createdAt: '2026-12-08T09:00:00.000Z',
    );

Role _cashierRole() => const Role(
  code: 'ROL-CAJERO',
  name: 'Cajero',
  kind: RoleKind.predefined,
  description: 'Cajero de punto de venta',
  permissions: <PermissionKey>[PermissionKeys.posOperate, PermissionKeys.salesViewOwn],
  scope: RoleScope(
    branches: ScopeBranches.active,
    sales: SalesScope.own,
    showCosts: false,
    customizeWidgets: false,
    showDestructive: false,
    configureNotifications: false,
  ),
  editable: false,
  deletable: false,
  accountsCount: 0,
  createdAt: '2026-12-07T09:00:00.000Z',
);

Role _adminRole() => const Role(
  code: 'ROL-ADMIN',
  name: 'Admin',
  kind: RoleKind.owner,
  description: 'Administrador del negocio',
  permissions: <PermissionKey>[PermissionKeys.posOperate, PermissionKeys.costsView],
  scope: RoleScope(
    branches: ScopeBranches.all,
    sales: SalesScope.consolidated,
    showCosts: true,
    customizeWidgets: true,
    showDestructive: true,
    configureNotifications: true,
  ),
  editable: true,
  deletable: true,
  accountsCount: 1,
  createdAt: '2026-12-07T09:00:00.000Z',
);

Account _activeAccount() => const Account(
  code: 'EMP-001',
  status: AccountStatus.active,
  failedAttempts: 0,
  pinFailedAttempts: 0,
);

Session _activeSession(String roleCode) => Session(
  id: 'SES-001',
  accountCode: 'EMP-001',
  roleCode: roleCode,
  activeBranchCode: 'SUC-001',
  startedAt: '2026-12-08T09:00:00.000Z',
  expiresAt: '2026-12-08T18:00:00.000Z',
  lastActivityAt: '2026-12-08T09:00:00.000Z',
  status: SessionStatus.active,
);

AuthUser _singleBranchUser() => const AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-CAJERO',
  branches: <String>['SUC-001'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

AuthUser _adminUser() => const AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-ADMIN',
  branches: <String>['SUC-001', 'SUC-002'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

SessionViewModel _buildSession(Role role, AuthUser user) =>
    SessionViewModel(MockAuthRepository(user: user, session: _activeSession(role.code)))
      ..setSessionData(role: role, account: _activeAccount());

void main() {
  group('ProductsViewModel — catálogo, filtros y costos', () {
    test('load carga productos desde el repositorio', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Producto A', categoryCode: 'CAT-001', activo: true),
          _product(code: 'P-002', name: 'Producto B', categoryCode: 'CAT-002', activo: false),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load();

      expect(vm.products.length, 2);
      expect(vm.products.first.code, 'P-001');
    });

    test('filteredProducts filtra por categoría', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Producto A', categoryCode: 'CAT-001', activo: true),
          _product(code: 'P-002', name: 'Producto B', categoryCode: 'CAT-002', activo: true),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load();
      vm.setCategoryFilter('CAT-001');

      expect(vm.filteredProducts, hasLength(1));
      expect(vm.filteredProducts.first.code, 'P-001');
    });

    test('filteredProducts filtra por activos solo', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Producto A', categoryCode: 'CAT-001', activo: true),
          _product(code: 'P-002', name: 'Producto B', categoryCode: 'CAT-001', activo: false),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load();
      vm.setActiveOnly(true);

      expect(vm.filteredProducts, hasLength(1));
      expect(vm.filteredProducts.first.code, 'P-001');
    });

    test('filteredProducts filtra por búsqueda de nombre', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Café molido', categoryCode: 'CAT-001', activo: true),
          _product(code: 'P-002', name: 'Té verde', categoryCode: 'CAT-001', activo: true),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load();
      vm.setSearchQuery('café');

      expect(vm.filteredProducts, hasLength(1));
      expect(vm.filteredProducts.first.code, 'P-001');
    });

    test('filteredProducts filtra por búsqueda de código', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Café molido', categoryCode: 'CAT-001', activo: true),
          _product(code: 'P-002', name: 'Té verde', categoryCode: 'CAT-001', activo: true),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load();
      vm.setSearchQuery('P-002');

      expect(vm.filteredProducts, hasLength(1));
      expect(vm.filteredProducts.first.code, 'P-002');
    });

    test('filteredProducts aplica múltiples filtros', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Café molido', categoryCode: 'CAT-001', activo: true),
          _product(code: 'P-002', name: 'Café en grano', categoryCode: 'CAT-002', activo: true),
          _product(code: 'P-003', name: 'Té verde', categoryCode: 'CAT-001', activo: false),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load();
      vm.setCategoryFilter('CAT-001');
      vm.setActiveOnly(true);
      vm.setSearchQuery('café');

      expect(vm.filteredProducts, hasLength(1));
      expect(vm.filteredProducts.first.code, 'P-001');
    });

    test('filteredProducts devuelve todos los productos sin filtros', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Producto A', categoryCode: 'CAT-001', activo: true),
          _product(code: 'P-002', name: 'Producto B', categoryCode: 'CAT-002', activo: false),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load();

      expect(vm.filteredProducts, hasLength(2));
    });

    test('showCosts es falso para cajero (G10 oculta costos al usuario común)', () {
      final repo = MockProductsRepository();
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      expect(vm.showCosts, isFalse);
    });

    test('showCosts es verdadero para admin', () {
      final repo = MockProductsRepository();
      final session = _buildSession(_adminRole(), _adminUser());
      final vm = ProductsViewModel(repo, session);

      expect(vm.showCosts, isTrue);
    });

    test('getProduct delega al repositorio', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Producto A', categoryCode: 'CAT-001', activo: true),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      final product = await vm.getProduct('P-001');

      expect(repo.getProductCalls, equals(<ProductCode>['P-001']));
      expect(product?.code, 'P-001');
    });

    test('getProduct devuelve null si no existe', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Producto A', categoryCode: 'CAT-001', activo: true),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      final product = await vm.getProduct('INE-X');

      expect(repo.getProductCalls, equals(<ProductCode>['INE-X']));
      expect(product, isNull);
    });

    test('getProductByBarcode delega al repositorio', () async {
      final repo = MockProductsRepository(
        products: <Product>[
          _product(code: 'P-001', name: 'Producto A', categoryCode: 'CAT-001', activo: true, barcode: '123456'),
        ],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      final product = await vm.getProductByBarcode('123456');

      expect(repo.getProductByBarcodeCalls, equals(<String>['123456']));
      expect(product?.code, 'P-001');
    });

    test('setCategoryFilter actualiza el filtro', () {
      final repo = MockProductsRepository();
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      vm.setCategoryFilter('CAT-001');

      expect(vm.categoryFilter, 'CAT-001');
    });

    test('setSearchQuery actualiza el filtro de búsqueda', () {
      final repo = MockProductsRepository();
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      vm.setSearchQuery('café');

      expect(vm.searchQuery, 'café');
    });

    test('setActiveOnly actualiza el filtro de activos', () {
      final repo = MockProductsRepository();
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      vm.setActiveOnly(true);

      expect(vm.activeOnly, isTrue);
    });

    test('load guarda activeOnly', () async {
      final repo = MockProductsRepository(
        products: <Product>[_product(code: 'P-001', name: 'A', categoryCode: 'CAT-001', activo: true)],
      );
      final session = _buildSession(_cashierRole(), _singleBranchUser());
      final vm = ProductsViewModel(repo, session);

      await vm.load(activeOnly: true);

      expect(vm.activeOnly, isTrue);
    });
  });
}
