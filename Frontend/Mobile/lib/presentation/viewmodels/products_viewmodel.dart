// Ticket FL-F1-19 — ViewModel de productos.
// Refs: Docs/01-Specs/Specs_v2.3.md §6.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class ProductsViewModel {
  ProductsViewModel(this._productsRepository, this._session);

  final ProductsRepository _productsRepository;
  final SessionViewModel _session;

  List<Product> _products = const [];
  String? _categoryFilter;
  String? _searchQuery;
  bool? _activeOnly;

  List<Product> get products => _products;

  bool get showCosts => _session.showCosts;

  String? get categoryFilter => _categoryFilter;

  String? get searchQuery => _searchQuery;

  bool? get activeOnly => _activeOnly;

  List<Product> get filteredProducts {
    var result = <Product>[..._products];

    if (_categoryFilter != null) {
      result = result.where((Product p) => p.categoryCode == _categoryFilter).toList();
    }

    if (_activeOnly != null && _activeOnly!) {
      result = result.where((Product p) => p.activo).toList();
    }

    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final query = _searchQuery!.toLowerCase();
      result = result.where((Product p) {
        return p.name.toLowerCase().contains(query) ||
            (p.code.toLowerCase().contains(query)) ||
            (p.barcode?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return result;
  }

  void setCategoryFilter(String? categoryCode) => _categoryFilter = categoryCode;

  void setSearchQuery(String? query) => _searchQuery = query;

  void setActiveOnly(bool? activeOnly) => _activeOnly = activeOnly;

  Future<void> load({bool activeOnly = false}) async {
    _products = await _productsRepository.listProducts(activeOnly: activeOnly);
    _activeOnly = activeOnly;
  }

  Future<Product?> getProduct(ProductCode code) async {
    return _productsRepository.getProduct(code);
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    return _productsRepository.getProductByBarcode(barcode);
  }
}
