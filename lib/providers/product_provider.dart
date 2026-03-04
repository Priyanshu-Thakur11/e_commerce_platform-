import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = false;

  /// Firestore subscription
  Stream<List<ProductModel>>? _productStream;

  List<ProductModel> get products => _filteredProducts;
  bool get isLoading => _isLoading;

  /// Load all products from Firestore
  void loadProducts() {
    _setLoading(true);

    try {
      _productStream = _productService.getProducts();
      _productStream!.listen(
        (productList) {
          _products = productList;
          _filteredProducts = List.from(_products);
          _setLoading(false);
        },
        onError: (error) {
          print("Error loading products: $error");
          _setLoading(false);
        },
      );
    } catch (e) {
      print("Exception in loadProducts: $e");
      _setLoading(false);
    }
  }

  /// Filter by category
  void filterByCategory(String category) {
    if (category.isEmpty) {
      _filteredProducts = List.from(_products);
    } else {
      _filteredProducts = _products
          .where((product) => product.category == category)
          .toList();
    }
    notifyListeners();
  }

  /// Search products by name
  void searchProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = List.from(_products);
    } else {
      _filteredProducts = _products
          .where(
            (product) =>
                product.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  /// Refresh products
  void refresh() {
    loadProducts();
  }

  /// Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
