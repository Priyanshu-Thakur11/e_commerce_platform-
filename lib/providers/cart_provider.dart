import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();

  List<CartModel> _items = [];
  bool _isLoading = false;

  List<CartModel> get items => _items;
  bool get isLoading => _isLoading;

  /// Listen to Cart Changes
  void listenToCart(String userId) {
    _cartService.getCartItems(userId).listen((cartItems) {
      _items = cartItems;
      notifyListeners();
    });
  }

  /// Add to Cart
  Future<void> addToCart({
    required String userId,
    required CartModel cartItem,
  }) async {
    await _cartService.addToCart(
      userId: userId,
      cartItem: cartItem,
    );
  }

  /// Update Quantity
  Future<void> updateQuantity({
    required String userId,
    required String productId,
    required int quantity,
  }) async {
    await _cartService.updateQuantity(
      userId: userId,
      productId: productId,
      quantity: quantity,
    );
  }

  /// Remove Item
  Future<void> removeItem({
    required String userId,
    required String productId,
  }) async {
    await _cartService.removeItem(
      userId: userId,
      productId: productId,
    );
  }

  /// Clear Cart
  Future<void> clearCart(String userId) async {
    await _cartService.clearCart(userId);
  }

  /// Total Cart Amount
  double get totalAmount {
    return _items.fold(
        0, (sum, item) => sum + (item.price * item.quantity));
  }

  /// Total Items Count
  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }
}
