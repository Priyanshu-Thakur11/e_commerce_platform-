import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../core/constants/firebase_collections.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create Order
  Future<void> createOrder(OrderModel order) async {
    final batch = _firestore.batch();

    final globalOrderRef = _firestore
        .collection(FirebaseCollections.orders)
        .doc(order.orderId);

    final userOrderRef = _firestore
        .collection(FirebaseCollections.users)
        .doc(order.userId)
        .collection(FirebaseCollections.orders)
        .doc(order.orderId);

    batch.set(globalOrderRef, order.toMap());
    batch.set(userOrderRef, order.toMap());

    await batch.commit();
  }

  /// Get User Orders
  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.orders)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
