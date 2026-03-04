import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../services/notification_service.dart';

class OrderProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  StreamSubscription<QuerySnapshot>? _subscription;
  String? _error;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> placeOrder({
    required String userId,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required String address,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Validate inputs
      if (userId.isEmpty) {
        throw Exception('User ID is empty');
      }
      if (items.isEmpty) {
        throw Exception('Cart is empty');
      }
      if (totalAmount <= 0) {
        throw Exception('Invalid total amount');
      }
      if (address.isEmpty) {
        throw Exception('Address is required');
      }

      debugPrint('=== Starting Order Placement ===');
      debugPrint('User ID: $userId');
      debugPrint('Items count: ${items.length}');
      debugPrint('Total amount: $totalAmount');
      debugPrint('Address: $address');

      // Create order data with server timestamp
      final orderData = {
        'userId': userId,
        'items': items,
        'totalAmount': totalAmount,
        'status': 'pending',
        'address': address,
        'createdAt': FieldValue.serverTimestamp(),
      };

      debugPrint('Order data prepared: ${orderData.toString()}');

      // Write to Firestore using add() - generates document ID automatically
      final docRef = await _firestore.collection('orders').add(orderData);
      final orderId = docRef.id;

      debugPrint('Order successfully written to Firestore');
      debugPrint('Generated Order ID: $orderId');

      // Show local notification for order placement
      try {
        await NotificationService().showOrderPlaced(
          title: 'Order Placed Successfully ✓',
          body: 'Your order #${orderId.substring(0, 6)} has been placed successfully.',
          payload: orderId,
        );
        debugPrint('Notification shown successfully');
      } catch (notifError) {
        debugPrint('Notification error (non-critical): $notifError');
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, st) {
      debugPrint('=== placeOrder FAILED ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: $st');
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void listenToOrders(String userId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription?.cancel();

    // Try the indexed query first; if it fails, fall back to simple where() + in-memory sort
    _subscription = _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
          try {
            _orders = snapshot.docs
                .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
                .toList();
          } catch (e, st) {
            debugPrint('Error mapping orders snapshot: $e');
            debugPrint('$st');
            _orders = [];
          }

          _isLoading = false;
          notifyListeners();
        }, onError: (err) {
          // If orderBy fails (e.g., missing index), fall back to simple query + in-memory sort
          debugPrint('listenToOrders orderBy query failed, trying fallback: $err');
          
          _subscription?.cancel();
          
          // Fallback: query without orderBy, then sort in memory
          _subscription = _firestore
              .collection('orders')
              .where('userId', isEqualTo: userId)
              .snapshots()
              .listen((snapshot) {
                try {
                  _orders = snapshot.docs
                      .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
                      .toList();
                  
                  // Sort by createdAt descending (newest first)
                  _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
                } catch (e, st) {
                  debugPrint('Error in fallback listener: $e');
                  debugPrint('$st');
                  _orders = [];
                }

                _isLoading = false;
                notifyListeners();
              }, onError: (err2) {
                debugPrint('Fallback listener also failed: $err2');
                _error = err2?.toString();
                _isLoading = false;
                notifyListeners();
              });
        });

    // Safety fallback: if no snapshot arrives in 8s, stop showing infinite loader
    Future.delayed(const Duration(seconds: 8), () {
      if (_isLoading && _orders.isEmpty) {
        debugPrint('listenToOrders: timeout waiting for initial snapshot');
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  /// Debug method: fetch all orders once (ignores user filter). Useful for diagnosing
  /// whether permissions/index/document fields are the problem.
  Future<void> fetchAllOrdersDebug() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('orders').orderBy('createdAt', descending: true).get();
      _orders = snapshot.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList();
    } catch (e, st) {
      debugPrint('fetchAllOrdersDebug failed: $e');
      debugPrint('$st');
      _error = e.toString();
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Debug method: fetch orders for a specific user once. Shows any permission errors or
  /// missing index exceptions immediately instead of waiting on the listener.
  Future<void> fetchUserOrdersOnce(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      _orders = snapshot.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList();

      // If no orders found in top-level 'orders' collection, try collectionGroup
      // in case orders are stored as subcollections (e.g. users/{uid}/orders).
      if (_orders.isEmpty) {
        try {
          final cgSnapshot = await _firestore
              .collectionGroup('orders')
              .where('userId', isEqualTo: userId)
              .orderBy('createdAt', descending: true)
              .get();

          if (cgSnapshot.docs.isNotEmpty) {
            _orders = cgSnapshot.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList();
          }
        } catch (e) {
          // collectionGroup may require an index; don't override original error, just log.
          debugPrint('collectionGroup fallback failed: $e');
        }
      }
    } catch (e, st) {
      debugPrint('fetchUserOrdersOnce failed: $e');
      debugPrint('$st');
      _error = e.toString();
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelOrder(String orderId) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': 'cancelled',
    });
  }

  void clear() {
    _subscription?.cancel();
    _orders = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
