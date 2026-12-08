// Ticket FL-F1-09 — Repositorio de productos y categorías.
// Refs: Docs/01-Specs/Specs_v2.3.md §6.2-6.4;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';

// ---------------------------------------------------------------------------
// Semilla mínima con 2 categorías y 3 productos
// ---------------------------------------------------------------------------

Map<String, dynamic> _buildSeed({
  List<Map<String, dynamic>>? products,
  List<Map<String, dynamic>>? categories,
}) => <String, dynamic>{
  'products': products ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'PROD-001',
          'name': 'Café de altura',
          'barcode': '7501031310001',
          'categoryCode': 'CAT-001',
          'salePrice': 185,
          'minimumStock': 5,
          'stock': 18,
          'stockState': 'Con stock',
          'activo': true,
          'createdAt': '2026-12-07T09:00:00.000Z',
        },
        <String, dynamic>{
          'code': 'PROD-002',
          'name': 'Grano de café',
          'barcode': '7501031310002',
          'categoryCode': 'CAT-001',
          'salePrice': 180,
          'minimumStock': 8,
          'stock': 3,
          'stockState': 'Bajo stock',
          'activo': true,
          'createdAt': '2026-12-07T09:00:00.000Z',
        },
        <String, dynamic>{
          'code': 'PROD-003',
          'name': 'Taza térmica',
          'barcode': '7501031310003',
          'categoryCode': 'CAT-002',
          'salePrice': 95,
          'minimumStock': 2,
          'stock': 0,
          'stockState': 'Agotado',
          'activo': false,
          'createdAt': '2026-12-07T09:00:00.000Z',
        },
      ],
  'categories': categories ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'CAT-001',
          'name': 'Café y té',
          'description': 'Granos, café molido y té.',
          'activeProductsCount': 2,
          'activo': true,
          'createdAt': '2026-12-07T09:00:00.000Z',
        },
        <String, dynamic>{
          'code': 'CAT-002',
          'name': 'Accesorios',
          'activeProductsCount': 1,
          'activo': true,
          'createdAt': '2026-12-07T09:00:00.000Z',
        },
      ],
};

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HttpProductsRepository — contrato', () {
    test('implementa ProductsRepository', () {
      final ProductsRepository repo = HttpProductsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
      expect(repo, isA<ProductsRepository>());
    });
  });

  group('Productos — CATALOGO_MOCK como fuente única', () {
    late ProductsRepository repo;

    setUp(() {
      repo = HttpProductsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listProducts devuelve todos los productos', () async {
      final List<Product> all = await repo.listProducts();
      expect(all, hasLength(3));
    });

    test('listProducts(activeOnly: true) filtra archivados', () async {
      final List<Product> active = await repo.listProducts(activeOnly: true);
      expect(active, hasLength(2));
      expect(active.every((Product p) => p.activo), isTrue);
    });

    test('getProduct devuelve producto existente', () async {
      final Product? product = await repo.getProduct('PROD-001');
      expect(product, isNotNull);
      expect(product!.name, 'Café de altura');
      expect(product.salePrice, 185);
    });

    test('getProduct devuelve null para código inexistente', () async {
      final Product? missing = await repo.getProduct('PROD-999');
      expect(missing, isNull);
    });

    test('getProductByBarcode devuelve producto correcto', () async {
      final Product? found = await repo.getProductByBarcode('7501031310002');
      expect(found, isNotNull);
      expect(found!.code, 'PROD-002');
    });

    test('getProductByBarcode devuelve null si barcode no existe', () async {
      final Product? notFound = await repo.getProductByBarcode('0000000000000');
      expect(notFound, isNull);
    });
  });

  group('Productos — creación', () {
    late ProductsRepository repo;

    setUp(() {
      repo = HttpProductsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('createProduct crea y devuelve el nuevo producto', () async {
      final Product created = await repo.createProduct(
        name: 'Cold brew 1 L',
        salePrice: 165,
        stock: 4,
        barcode: '7501031310099',
        categoryCode: 'CAT-001',
        minimumStock: 12,
      );
      expect(created.name, 'Cold brew 1 L');
      expect(created.activo, isTrue);
      expect(created.stockState, StockStates.bajoStock);

      final Product? fetched = await repo.getProduct(created.code);
      expect(fetched, isNotNull);
    });

    test('stockState es "Con stock" cuando stock > minimumStock', () async {
      final Product p = await repo.createProduct(
        name: 'Producto abundante',
        salePrice: 50,
        stock: 100,
        minimumStock: 10,
      );
      expect(p.stockState, StockStates.conStock);
    });

    test('stockState es "Agotado" cuando stock == 0 con umbral', () async {
      final Product p = await repo.createProduct(
        name: 'Producto agotado',
        salePrice: 50,
        stock: 0,
        minimumStock: 5,
      );
      expect(p.stockState, StockStates.agotado);
    });

    test('stockState es "Sin alerta" cuando no hay minimumStock', () async {
      final Product p = await repo.createProduct(
        name: 'Producto sin umbral',
        salePrice: 50,
        stock: 0,
      );
      expect(p.stockState, StockStates.sinAlerta);
    });

    test('createProduct lanza duplicateBarcode si barcode ya existe', () async {
      await expectLater(
        repo.createProduct(
          name: 'Duplicado',
          salePrice: 100,
          stock: 5,
          barcode: '7501031310001', // ya existe en PROD-001
        ),
        throwsA(
          isA<ProductException>().having(
            (ProductException e) => e.code,
            'code',
            ProductErrorCode.duplicateBarcode,
          ),
        ),
      );
    });

    test('createProduct lanza invalidCategory si categoría no existe', () async {
      await expectLater(
        repo.createProduct(
          name: 'Sin categoría',
          salePrice: 100,
          stock: 5,
          categoryCode: 'CAT-999',
        ),
        throwsA(
          isA<ProductException>().having(
            (ProductException e) => e.code,
            'code',
            ProductErrorCode.invalidCategory,
          ),
        ),
      );
    });

    test(
      'createProduct lanza invalidCategory si la categoría está archivada',
      () async {
        final ProductsRepository repoWithArchivedCat = HttpProductsRepository(
          apiClient: ApiClient(
            seedLoader: () async => _buildSeed(
              categories: <Map<String, dynamic>>[
                <String, dynamic>{
                  'code': 'CAT-001',
                  'name': 'Café y té',
                  'activeProductsCount': 0,
                  'activo': false, // archivada
                  'createdAt': '2026-12-07T09:00:00.000Z',
                },
              ],
            ),
          ),
        );
        await expectLater(
          repoWithArchivedCat.createProduct(
            name: 'Producto nuevo',
            salePrice: 100,
            stock: 5,
            categoryCode: 'CAT-001',
          ),
          throwsA(isA<ProductException>()),
        );
      },
    );
  });

  group('Productos — actualización y archivado', () {
    late ProductsRepository repo;

    setUp(() {
      repo = HttpProductsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('updateProduct actualiza campos y recalcula stockState', () async {
      final Product updated = await repo.updateProduct(
        'PROD-002',
        <String, dynamic>{'stock': 20},
      );
      expect(updated.stock, 20);
      expect(updated.stockState, StockStates.conStock);
    });

    test('archiveProduct pone activo = false', () async {
      final Product archived = await repo.archiveProduct('PROD-001');
      expect(archived.activo, isFalse);

      final List<Product> active = await repo.listProducts(activeOnly: true);
      expect(active.any((Product p) => p.code == 'PROD-001'), isFalse);
    });

    test('archiveProduct lanza notFound para producto inexistente', () async {
      await expectLater(
        repo.archiveProduct('PROD-999'),
        throwsA(
          isA<ProductException>().having(
            (ProductException e) => e.code,
            'code',
            ProductErrorCode.notFound,
          ),
        ),
      );
    });
  });

  group('Categorías — CATALOGO_MOCK como fuente única', () {
    late ProductsRepository repo;

    setUp(() {
      repo = HttpProductsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listCategories devuelve todas las categorías', () async {
      final List<ProductCategory> all = await repo.listCategories();
      expect(all, hasLength(2));
    });

    test('listCategories(activeOnly: true) filtra archivadas', () async {
      final ProductsRepository repoMixed = HttpProductsRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(
            categories: <Map<String, dynamic>>[
              <String, dynamic>{
                'code': 'CAT-001',
                'name': 'Café y té',
                'activeProductsCount': 2,
                'activo': true,
                'createdAt': '2026-12-07T09:00:00.000Z',
              },
              <String, dynamic>{
                'code': 'CAT-005',
                'name': 'Archivada',
                'activeProductsCount': 0,
                'activo': false,
                'createdAt': '2026-12-07T09:00:00.000Z',
              },
            ],
          ),
        ),
      );
      final List<ProductCategory> active =
          await repoMixed.listCategories(activeOnly: true);
      expect(active, hasLength(1));
      expect(active.first.activo, isTrue);
    });

    test('getCategory devuelve categoría existente', () async {
      final ProductCategory? cat = await repo.getCategory('CAT-001');
      expect(cat, isNotNull);
      expect(cat!.name, 'Café y té');
    });

    test('getCategory devuelve null para código inexistente', () async {
      final ProductCategory? missing = await repo.getCategory('CAT-999');
      expect(missing, isNull);
    });

    test('createCategory crea y devuelve la nueva categoría', () async {
      final ProductCategory created = await repo.createCategory(
        name: 'Panadería',
        description: 'Pan artesanal',
      );
      expect(created.name, 'Panadería');
      expect(created.activo, isTrue);
      expect(created.activeProductsCount, 0);

      final ProductCategory? fetched = await repo.getCategory(created.code);
      expect(fetched, isNotNull);
    });

    test('archiveCategory archiva la categoría', () async {
      final ProductCategory archived = await repo.archiveCategory('CAT-002');
      expect(archived.activo, isFalse);

      final List<ProductCategory> active =
          await repo.listCategories(activeOnly: true);
      expect(active.any((ProductCategory c) => c.code == 'CAT-002'), isFalse);
    });

    test(
      'archiveCategory lanza notFound para categoría inexistente',
      () async {
        await expectLater(
          repo.archiveCategory('CAT-999'),
          throwsA(
            isA<ProductException>().having(
              (ProductException e) => e.code,
              'code',
              ProductErrorCode.notFound,
            ),
          ),
        );
      },
    );
  });
}
