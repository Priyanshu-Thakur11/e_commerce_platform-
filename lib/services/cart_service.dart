import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_model.dart';
import '../core/constants/firebase_collections.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add to Cart
  Future<void> addToCart({
    required String userId,
    required CartModel cartItem,
  }) async {
    final cartRef = _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.cart)
        .doc(cartItem.productId);

    final doc = await cartRef.get();

    if (doc.exists) {
      // Increase quantity if already exists
      await cartRef.update({
        "quantity": FieldValue.increment(1),
      });
    } else {
      await cartRef.set(cartItem.toMap());
    }
  }

  /// Fetch Cart Items
  Stream<List<CartModel>> getCartItems(String userId) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.cart)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CartModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Update Quantity
  Future<void> updateQuantity({
    required String userId,
    required String productId,
    required int quantity,
  }) async {
    await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.cart)
        .doc(productId)
        .update({
      "quantity": quantity,
    });
  }

  /// Remove Item
  Future<void> removeItem({
    required String userId,
    required String productId,
  }) async {
    await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.cart)
        .doc(productId)
        .delete();
  }

  /// Clear Cart
  Future<void> clearCart(String userId) async {
    final snapshot = await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.cart)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
