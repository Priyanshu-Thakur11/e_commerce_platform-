import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = false;

  Stream<List<ProductModel>>? _productStream;
  StreamSubscription<List<ProductModel>>? _productSubscription;

  /// 🔥 FIX: fallback logic
  List<ProductModel> get products =>
      _filteredProducts.isEmpty ? _products : _filteredProducts;

  bool get isLoading => _isLoading;

  /// LOAD PRODUCTS
  void loadProducts() {
    _setLoading(true);

    try {
      // Cancel previous subscription if any to avoid duplicates
      _productSubscription?.cancel();

      _productStream = _productService.getProducts();

      _productSubscription = _productStream!.listen(
        (productList) async {
          _products = productList;

          // 🔥 FIX: reset filtered list properly
          _filteredProducts = [];

          // If the stream yields zero, attempt a one-time fetch to diagnose
          // whether documents exist or if permissions are blocking realtime.
          if (_products.isEmpty) {
            final fallback = await _productService.fetchProductsOnce();
            if (fallback.isNotEmpty) {
              // Fallback succeeded — use it.
              _products = fallback;
            } else {
              // Still empty: likely no products in Firestore or permissions
              // prevented reads. In debug mode, seed a small sample so the
              // UI remains usable during local development.
              if (kDebugMode) {
                _products = [
                  ProductModel(
                    id: 'debug-sample',
                    name: 'Sample Product',
                    description: 'This is a local debug sample product.',
                    imageUrl: '',
                    price: 99.0,
                    stock: 10,
                    category: 'Debug',
                    vendorId: 'debug',
                    createdAt: null,
                  ),
                ];
                print('⚙️ Debug: seeded sample product for UI');
              }
            }
          }

          _setLoading(false);

          print("✅ Products loaded: ${_products.length}");
        },
        onError: (error) async {
          print("❌ Firestore Error (stream): $error");
          // Try a one-time fetch to get clearer errors (permission-denied etc.)
          final fallback = await _productService.fetchProductsOnce();
          if (fallback.isNotEmpty) {
            _products = fallback;
            print("✅ Products loaded from one-time fetch: ${_products.length}");
          } else {
            print("❌ One-time fetch returned 0 products or failed.");
            _products = [];
          }

          _setLoading(false);
        },
      );
    } catch (e) {
      print("❌ Exception: $e");
      _setLoading(false);
    }
  }

  /// SEARCH
  void searchProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = [];
    } else {
      _filteredProducts = _products
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  /// FILTER
  void filterByCategory(String category) {
    if (category.isEmpty) {
      _filteredProducts = [];
    } else {
      _filteredProducts = _products
          .where((p) => p.category == category)
          .toList();
    }
    notifyListeners();
  }

  /// REFRESH
  void refresh() {
    loadProducts();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
