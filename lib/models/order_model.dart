import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String orderId;
  final String userId;
  final List<Map<String, dynamic>> items;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final String address;

  OrderModel({
    required this.orderId,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.address,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'items': items,
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'address': address,
    };
  }

  /// Create OrderModel from Firestore map. If [docId] is provided it will be used
  /// as `orderId`, otherwise `map['orderId']` is used.
  factory OrderModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    final Timestamp? ts = map['createdAt'] is Timestamp
        ? map['createdAt'] as Timestamp
        : null;

    return OrderModel(
      orderId: docId ?? map['orderId'] ?? '',
      userId: map['userId'] ?? '',
      items: List<Map<String, dynamic>>.from(map['items'] ?? []),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      status: map['status'] ?? '',
      createdAt: ts?.toDate() ?? DateTime.now(),
      address: map['address'] ?? '',
    );
  }
}
