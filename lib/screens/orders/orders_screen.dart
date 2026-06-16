import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';

class OrderScreen extends StatefulWidget {
  final VoidCallback? onContinueShopping;
  const OrderScreen({super.key, this.onContinueShopping});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;
      if (userId != null) {
        Provider.of<OrderProvider>(context, listen: false).listenToOrders(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final auth = context.watch<AuthProvider>();

    if (auth.user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: _buildAppBar(),
        body: const Center(child: Text('Please log in securely to view history', style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: _buildAppBar(),
      body: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : orderProvider.orders.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 16, bottom: 110, left: 24, right: 24),
                  itemCount: orderProvider.orders.length,
                  itemBuilder: (context, index) => _buildPremiumOrderCard(orderProvider.orders[index]),
                ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: const Color(0xFFF7F8FA),
      title: const Text('Order History', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: -0.5)),
      centerTitle: false,
      iconTheme: const IconThemeData(color: Colors.black87),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20)]), child: const Icon(Icons.inventory_2_outlined, size: 60, color: Colors.black87)),
          const SizedBox(height: 24),
          const Text('No Orders Yet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Your purchased items will beautifully appear here.', style: TextStyle(fontSize: 15, color: Colors.grey.shade500)),
          const SizedBox(height: 48),
          InkWell(
            onTap: () {
              if (widget.onContinueShopping != null) {
                widget.onContinueShopping!();
              } else if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(30)), child: const Text('Start Shopping', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumOrderCard(dynamic order) {
    Color badgeColor;
    Color badgeBg;
    String statusStr;

    if (order.status == 'completed') {
      badgeColor = Colors.green.shade700;
      badgeBg = Colors.green.shade50;
      statusStr = 'Delivered';
    } else if (order.status == 'cancelled') {
      badgeColor = Colors.red.shade700;
      badgeBg = Colors.red.shade50;
      statusStr = 'Cancelled';
    } else {
      badgeColor = Colors.orange.shade800;
      badgeBg = Colors.orange.shade50;
      statusStr = 'Processing';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8))]),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 8),
          iconColor: Colors.black87,
          collapsedIconColor: Colors.grey.shade400,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Order #${order.orderId.substring(0, 8).toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black)),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(20)), child: Text(statusStr, style: TextStyle(color: badgeColor, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.5))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_month_rounded, size: 16, color: Colors.grey.shade400),
                  const SizedBox(width: 6),
                  Text(_formatDate(order.createdAt), style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text('₹${order.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black)),
                ],
              ),
            ],
          ),
          children: [
            Container(
              decoration: BoxDecoration(color: const Color(0xFFFAFBFC), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24))),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delivery Address', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.grey.shade500)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle), child: const Icon(Icons.location_on_rounded, size: 16, color: Colors.black54)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(order.address, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87, height: 1.4))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Purchased Items', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.grey.shade500)),
                  const SizedBox(height: 12),
                  ...order.items.map((item) {
                    final imageUrl = item['imageUrl'] ?? '';
                    final name = item['name'] ?? 'Unknown';
                    final quantity = item['quantity'] ?? 0;
                    final price = (item['price'] ?? 0).toDouble();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                      child: Row(
                        children: [
                          ClipRRect(borderRadius: BorderRadius.circular(10), child: imageUrl.isNotEmpty ? Image.network(imageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _imgPlaceholder()) : _imgPlaceholder()),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text('Qty: $quantity', style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          Text('₹${(price * quantity).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(width: 50, height: 50, color: Colors.grey.shade100, child: Icon(Icons.shopping_bag_rounded, color: Colors.grey.shade300, size: 20));

  String _formatDate(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}
