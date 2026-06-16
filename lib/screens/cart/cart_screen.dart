import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_buyer_appp/providers/cart_provider.dart';
import 'package:ecommerce_buyer_appp/providers/auth_provider.dart';
import 'package:ecommerce_buyer_appp/providers/order_provider.dart';
import 'package:ecommerce_buyer_appp/screens/orders/orders_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isPlacing = false;

  @override
  void initState() {
    super.initState();
    final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;
    if (userId != null) {
      Provider.of<CartProvider>(context, listen: false).listenToCart(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    final userId = authProvider.user?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7F8FA),
        title: const Text(
          'Shopping Bag',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: -0.5),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: cartProvider.items.isEmpty
          ? _buildEmptyCart()
          : Stack(
              children: [
                // MAIN CART LIST
                ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 200, left: 16, right: 16),
                  itemCount: cartProvider.items.length,
                  itemBuilder: (context, index) {
                    final item = cartProvider.items[index];
                    final itemTotal = item.price * item.quantity;
                    return _buildLuxuryCartItem(context, item, itemTotal, cartProvider, userId);
                  },
                ),

                // FLOATING CHECKOUT PANEL
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    padding: const EdgeInsets.only(top: 24, bottom: 32, left: 24, right: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Subtotal', style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500)),
                            Text('₹${cartProvider.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Shipping', style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500)),
                            const Text('Complimentary', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w700, fontSize: 16)),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            Text('₹${cartProvider.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.black)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        
                        // LUXURY CHECKOUT BUTTON
                        InkWell(
                          onTap: (_isPlacing || userId == null || cartProvider.items.isEmpty) ? null : () => _placeOrder(userId, cartProvider, orderProvider),
                          child: Container(
                            height: 60,
                            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))]),
                            alignment: Alignment.center,
                            child: _isPlacing
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text('Checkout', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLuxuryCartItem(BuildContext context, dynamic item, double itemTotal, CartProvider cartProvider, String? userId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))]),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: item.imageUrl.isNotEmpty
                ? Image.network(item.imageUrl, width: 90, height: 90, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placholderImage())
                : _placholderImage(),
          ),
          const SizedBox(width: 16),
          // DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, height: 1.2))),
                    GestureDetector(
                      onTap: () { if (userId != null) cartProvider.removeItem(userId: userId, productId: item.productId); },
                      child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle), child: Icon(Icons.close_rounded, color: Colors.red.shade400, size: 16)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('₹${item.price.toStringAsFixed(2)}', style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // QUANTITY CONTROL
                    Container(
                      decoration: BoxDecoration(color: const Color(0xFFF7F8FA), borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      child: Row(
                        children: [
                          _quantBtn(Icons.remove_rounded, () { if (userId != null && item.quantity > 1) cartProvider.updateQuantity(userId: userId, productId: item.productId, quantity: item.quantity - 1); }),
                          Container(width: 30, alignment: Alignment.center, child: Text(item.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                          _quantBtn(Icons.add_rounded, () { if (userId != null) cartProvider.updateQuantity(userId: userId, productId: item.productId, quantity: item.quantity + 1); }),
                        ],
                      ),
                    ),
                    Text('₹${itemTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(width: 28, height: 28, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]), child: Icon(icon, size: 16, color: Colors.black87)),
    );
  }

  Widget _placholderImage() => Container(width: 90, height: 90, color: Colors.grey.shade100, child: Icon(Icons.shopping_bag_rounded, color: Colors.grey.shade300, size: 30));

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]), child: const Icon(Icons.shopping_bag_outlined, size: 60, color: Colors.black87)),
          const SizedBox(height: 24),
          const Text('Your Bag is Empty', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Sign in or add items to see them here.', style: TextStyle(fontSize: 15, color: Colors.grey.shade500)),
          const SizedBox(height: 48),
          InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(30)), child: const Text('Start Shopping', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
          ),
        ],
      ),
    );
  }

  Future<void> _placeOrder(String userId, CartProvider cartProvider, OrderProvider orderProvider) async {
    setState(() => _isPlacing = true);
    try {
      final items = cartProvider.items.map((e) => e.toMap()).toList();
      final success = await orderProvider.placeOrder(userId: userId, items: items, totalAmount: cartProvider.totalAmount, address: 'Default Address');

      if (success && mounted) {
        await cartProvider.clearCart(userId);
        _showSuccessPopup();
      } else if (mounted) {
        _showErrorPopup(orderProvider.error ?? 'Failed to place order.');
      }
    } catch (e) {
      if (mounted) _showErrorPopup(e.toString());
    } finally {
      if (mounted) setState(() => _isPlacing = false);
    }
  }

  void _showSuccessPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle), child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 60)),
              const SizedBox(height: 24),
              const Text('Order Confirmed!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Text('Your premium order has been successfully placed and is being prepared.', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade600, height: 1.4)),
              const SizedBox(height: 32),
              InkWell(
                onTap: () { Navigator.pop(context); Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OrderScreen())); },
                child: Container(width: double.infinity, height: 55, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)), alignment: Alignment.center, child: const Text('Track Order', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorPopup(String msg) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle), child: const Icon(Icons.error_outline_rounded, color: Colors.red, size: 60)),
              const SizedBox(height: 24),
              const Text('Payment Failed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Text(msg, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade600, height: 1.4)),
              const SizedBox(height: 32),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Container(width: double.infinity, height: 55, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)), alignment: Alignment.center, child: const Text('Try Again', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
