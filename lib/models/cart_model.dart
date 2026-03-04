import 'package:cloud_firestore/cloud_firestore.dart';

class CartModel {
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final Timestamp? addedAt;

  CartModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    this.addedAt,
  });

  /// Convert Firestore → CartModel
  factory CartModel.fromMap(Map<String, dynamic> map, String docId) {
    return CartModel(
      productId: docId,
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      addedAt: map['addedAt'],
    );
  }

  /// Convert CartModel → Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      // FieldValue.serverTimestamp() is not supported inside arrays.
      // Use a client timestamp for item-level times (or omit it) so
      // the map can safely be stored inside an array field.
      'addedAt': addedAt ?? Timestamp.now(),
    };
  }

  /// CopyWith (for quantity update)
  CartModel copyWith({
    String? productId,
    String? name,
    String? imageUrl,
    double? price,
    int? quantity,
    Timestamp? addedAt,
  }) {
    return CartModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  /// Total price for single cart item
  double get totalPrice => price * quantity;
}
