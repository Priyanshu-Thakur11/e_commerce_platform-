import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final int stock;
  final String category;
  final String vendorId;
  final Timestamp? createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.stock,
    required this.category,
    required this.vendorId,
    this.createdAt,
  });

  /// Convert Firestore document to ProductModel
  factory ProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      stock: map['stock'] ?? 0,
      category: map['category'] ?? '',
      vendorId: map['vendorId'] ?? '',
      createdAt: map['createdAt'] as Timestamp?,
    );
  }

  /// Convert ProductModel to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'stock': stock,
      'category': category,
      'vendorId': vendorId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
