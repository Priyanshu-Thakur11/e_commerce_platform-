import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import 'users_list_screen.dart';
import '../../core/constants/app_colors.dart';
import 'admin_chats_screen.dart';


class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _dashboardCard(
              title: "Total Products",
              value: productProvider.products.length.toString(),
              icon: Icons.inventory,
              color: AppColors.primary,
              onTap: () {
                // Navigate to product management
              },
            ),
            _dashboardCard(
              title: "Total Orders",
              value: orderProvider.orders.length.toString(),
              icon: Icons.shopping_bag,
              color: Colors.orange,
              onTap: () {
                // Navigate to order management
              },
            ),
            _dashboardCard(
              title: "Total Users",
              value: "Users",
              icon: Icons.people,
              color: Colors.green,
              onTap: () {
                // Open users list where admin can start chats with individual users
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UsersListScreen()),
                );
              },
            ),
            _dashboardCard(
              title: "Inbox Messages",
              value: "Chats",
              icon: Icons.forum,
              color: Colors.blueAccent,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminChatsScreen()),
                );
              },
            ),
            _dashboardCard(
              title: "Add Product",
              value: "+",
              icon: Icons.add_box,
              color: Colors.purple,
              onTap: () {
                // Navigate to Add Product Screen
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 16),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
