// Ticket FL-F1-09 — Repositorio de productos y categorías.
// Refs: Docs/01-Specs/Specs_v2.3.md §6.2-6.4;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/catalog.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum ProductErrorCode {
  notFound,
  duplicateCode,
  duplicateBarcode,
  invalidCategory,
  network,
  server,
  unknown,
}

class ProductException implements Exception {
  const ProductException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final ProductErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'ProductException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class ProductsRepository {
  /// Lista todos los productos; [activeOnly] filtra archivados.
  Future<List<Product>> listProducts({bool activeOnly = false});

  /// Devuelve null si no existe.
  Future<Product?> getProduct(ProductCode code);

  /// Busca por código de barras; devuelve null si no existe.
  Future<Product?> getProductByBarcode(String barcode);

  /// Crea un producto. Lanza [ProductException] si el código o barcode
  /// ya existe, o si la categoría no existe.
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
  });

  /// Actualiza campos de un producto. Solo los campos presentes en [changes]
  /// son modificados.
  Future<Product> updateProduct(ProductCode code, Map<String, dynamic> changes);

  /// Archiva un producto (activo → false). No lo elimina.
  Future<Product> archiveProduct(ProductCode code);

  // --- Categorías ---

  /// Lista todas las categorías; [activeOnly] filtra archivadas.
  Future<List<ProductCategory>> listCategories({bool activeOnly = false});

  /// Devuelve null si no existe.
  Future<ProductCategory?> getCategory(CategoryCode code);

  /// Crea una categoría.
  Future<ProductCategory> createCategory({
    required String name,
    String? description,
  });

  /// Actualiza una categoría.
  Future<ProductCategory> updateCategory(
    CategoryCode code,
    Map<String, dynamic> changes,
  );

  /// Archiva una categoría. Los productos con esa categoría conservan su
  /// referencia pero quedarán con categoría archivada (§6.4).
  Future<ProductCategory> archiveCategory(CategoryCode code);
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpProductsRepository implements ProductsRepository {
  HttpProductsRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  // -------------------------------------------------------------------------
  // Productos
  // -------------------------------------------------------------------------

  @override
  Future<List<Product>> listProducts({bool activeOnly = false}) =>
      _guard(() async {
        final Response<dynamic> response = await _api.get(
          '/${ApiResources.products}',
        );
        final Iterable<Product> products = _asMapList(response.data)
            .map(Product.fromJson);
        return activeOnly
            ? products.where((Product p) => p.activo).toList()
            : products.toList();
      });

  @override
  Future<Product?> getProduct(ProductCode code) => _guard(() async {
    try {
      final Response<dynamic> response = await _api.get(
        '/${ApiResources.products}/$code',
      );
      if (response.data == null) return null;
      return Product.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<Product?> getProductByBarcode(String barcode) => _guard(() async {
    final List<Product> all = await listProducts();
    for (final Product p in all) {
      if (p.barcode == barcode) return p;
    }
    return null;
  });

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
  }) => _guard(() async {
    // Verificar categoría existe si se proporciona.
    if (categoryCode != null) {
      final ProductCategory? cat = await getCategory(categoryCode);
      if (cat == null || !cat.activo) {
        throw ProductException(
          code: ProductErrorCode.invalidCategory,
          message: 'Categoría $categoryCode no existe o está archivada.',
        );
      }
    }

    // Verificar barcode único.
    if (barcode != null && barcode.isNotEmpty) {
      final Product? existing = await getProductByBarcode(barcode);
      if (existing != null) {
        throw ProductException(
          code: ProductErrorCode.duplicateBarcode,
          message: 'Ya existe un producto con el código de barras $barcode.',
        );
      }
    }

    final String stockState = _computeStockState(stock, minimumStock);

    final Response<dynamic> response = await _api.post(
      '/${ApiResources.products}',
      data: <String, dynamic>{
        'name': name.trim(),
        'description': description,
        'barcode': barcode,
        'categoryCode': categoryCode,
        'unitOfMeasure': unitOfMeasure,
        'imageUrl': imageUrl,
        'salePrice': salePrice,
        'acquisitionCost': acquisitionCost,
        'minimumStock': minimumStock,
        'stock': stock,
        'stockState': stockState,
        'activo': true,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
    return Product.fromJson(_asMap(response.data));
  });

  @override
  Future<Product> updateProduct(
    ProductCode code,
    Map<String, dynamic> changes,
  ) => _guard(() async {
    // Si se actualiza stock o minimumStock recompute stockState.
    if (changes.containsKey('stock') || changes.containsKey('minimumStock')) {
      final Product? current = await getProduct(code);
      if (current == null) {
        throw ProductException(
          code: ProductErrorCode.notFound,
          message: 'Producto $code no encontrado.',
        );
      }
      final int newStock = (changes['stock'] as num?)?.toInt() ?? current.stock;
      final int? newMin = changes.containsKey('minimumStock')
          ? (changes['minimumStock'] as num?)?.toInt()
          : current.minimumStock;
      changes = <String, dynamic>{
        ...changes,
        'stockState': _computeStockState(newStock, newMin),
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
    } else {
      changes = <String, dynamic>{
        ...changes,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
    }

    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.products}/$code',
      data: changes,
    );
    return Product.fromJson(_asMap(response.data));
  });

  @override
  Future<Product> archiveProduct(ProductCode code) => _guard(() async {
    final Product? existing = await getProduct(code);
    if (existing == null) {
      throw ProductException(
        code: ProductErrorCode.notFound,
        message: 'Producto $code no encontrado.',
      );
    }
    return updateProduct(code, <String, dynamic>{'activo': false});
  });

  // -------------------------------------------------------------------------
  // Categorías
  // -------------------------------------------------------------------------

  @override
  Future<List<ProductCategory>> listCategories({bool activeOnly = false}) =>
      _guard(() async {
        final Response<dynamic> response = await _api.get(
          '/${ApiResources.categories}',
        );
        final Iterable<ProductCategory> cats = _asMapList(response.data)
            .map(ProductCategory.fromJson);
        return activeOnly
            ? cats.where((ProductCategory c) => c.activo).toList()
            : cats.toList();
      });

  @override
  Future<ProductCategory?> getCategory(CategoryCode code) => _guard(() async {
    try {
      final Response<dynamic> response = await _api.get(
        '/${ApiResources.categories}/$code',
      );
      if (response.data == null) return null;
      return ProductCategory.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<ProductCategory> createCategory({
    required String name,
    String? description,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.post(
      '/${ApiResources.categories}',
      data: <String, dynamic>{
        'name': name.trim(),
        'description': description,
        'activeProductsCount': 0,
        'activo': true,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
    return ProductCategory.fromJson(_asMap(response.data));
  });

  @override
  Future<ProductCategory> updateCategory(
    CategoryCode code,
    Map<String, dynamic> changes,
  ) => _guard(() async {
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.categories}/$code',
      data: changes,
    );
    return ProductCategory.fromJson(_asMap(response.data));
  });

  @override
  Future<ProductCategory> archiveCategory(CategoryCode code) => _guard(() async {
    final ProductCategory? existing = await getCategory(code);
    if (existing == null) {
      throw ProductException(
        code: ProductErrorCode.notFound,
        message: 'Categoría $code no encontrada.',
      );
    }
    return updateCategory(code, <String, dynamic>{'activo': false});
  });

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  /// §6.2: sin umbral → sinAlerta; agotado si stock == 0 con umbral.
  static String _computeStockState(int stock, int? minimumStock) {
    if (minimumStock == null) return StockStates.sinAlerta;
    if (stock == 0) return StockStates.agotado;
    if (stock <= minimumStock) return StockStates.bajoStock;
    return StockStates.conStock;
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) {
      return data.cast<String, dynamic>();
    }
    throw const ProductException(
      code: ProductErrorCode.server,
      message: 'Respuesta de producto inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const ProductException(
      code: ProductErrorCode.server,
      message: 'Lista de productos inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ProductException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw ProductException(
        code: ProductErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  ProductException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error en repositorio de productos');

    if (status == 404) {
      return ProductException(
        code: ProductErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return ProductException(
        code: ProductErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ProductException(
        code: ProductErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return ProductException(
      code: ProductErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
