import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_buyer_appp/providers/product_provider.dart';
import 'package:ecommerce_buyer_appp/providers/cart_provider.dart';
import 'package:ecommerce_buyer_appp/providers/auth_provider.dart';
import 'package:ecommerce_buyer_appp/models/cart_model.dart';
import 'package:ecommerce_buyer_appp/screens/cart/cart_screen.dart';
import 'package:ecommerce_buyer_appp/screens/orders/orders_screen.dart';
import 'package:ecommerce_buyer_appp/screens/profile/profile_screen.dart';
import 'package:ecommerce_buyer_appp/screens/chat/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // Do not call _buildHomeScreen() here because it depends on InheritedWidgets
    // (Provider) and calling it during initState causes a runtime error.
    // We'll build the home screen lazily from build() when selected.
    _screens = [
      const SizedBox.shrink(),
      // Pass a callback so the Orders screen can switch back to Home safely.
      OrderScreen(onContinueShopping: () => setState(() => _selectedIndex = 0)),
      ChatScreen(adminId: 'admin'),
      const ProfileScreen(),
    ];

    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    productProvider.loadProducts();

    final userId = authProvider.user?.uid;
    if (userId != null) {
      cartProvider.listenToCart(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      // Build the home screen lazily so provider dependence happens after initState
      body: _selectedIndex == 0 ? _buildHomeScreen() : _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          // Check if user is logged in for Chat tab
          if (index == 2) {
            if (authProvider.user == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please login to access chat')),
              );
              return;
            }
          }
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeScreen() {
    final productProvider = context.watch<ProductProvider>();
    final cartProvider = context.watch<CartProvider>();
    final authProvider = context.watch<AuthProvider>();
    final userId = authProvider.user?.uid;

    final banners = [
      'https://discover.zestmoney.in/wp-content/uploads/2020/11/Landing-page-banner-scaled.jpg',
      'https://www.42signals.com/wp-content/uploads/2024/09/42S-Website-Banner-Template-15.png',
      'https://media.fashionnetwork.com/cdn-cgi/image/format=auto/m/9bbd/9239/870e/e447/99b3/8373/ab91/11fa/889e/3896/3896.jpeg',
    ];

    final categories = [
      {'name': 'Grocery', 'icon': Icons.local_grocery_store},
      {'name': 'Fashion', 'icon': Icons.checkroom},
      {'name': 'Electronics', 'icon': Icons.electrical_services},
      {'name': 'Home', 'icon': Icons.home},
      {'name': 'Beauty', 'icon': Icons.brush},
      {'name': 'Sports', 'icon': Icons.sports_soccer},
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Image.network(
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR1oJ1RTPkx9PqUTQ06fzyXA_qmHXSdV0DLgA&s',
              height: 40,
            ),
            const SizedBox(width: 6),
            const Text(
              "ShopEasy",
              style: TextStyle(
                color: Colors.indigo,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 24,
                  color: Colors.indigo,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
              ),
              if (cartProvider.totalItems > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      cartProvider.totalItems.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => productProvider.refresh(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(12),
                  child: TextField(
                    onChanged: productProvider.searchProducts,
                    decoration: InputDecoration(
                      hintText: "Search for products, brands...",
                      prefixIcon: const Icon(Icons.search, size: 22),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),

              // Banner Carousel
              SizedBox(
                height: 140,
                child: PageView.builder(
                  controller: PageController(viewportFraction: 0.9),
                  itemCount: banners.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(banners[index], fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Categories Horizontal Scroll
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (_, index) {
                    final cat = categories[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.indigo[50],
                            child: Icon(
                              cat['icon'] as IconData,
                              color: Colors.indigo,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cat['name'] as String,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Multiple Horizontal Rows (Flipkart style)
                _buildHorizontalRow(
                title: "Trending",
                products: productProvider.products,
                cartProvider: cartProvider,
                userId: userId,
              ),
              _buildHorizontalRow(
                title: "Recommended",
                products: productProvider.products.reversed.toList(),
                cartProvider: cartProvider,
                userId: userId,
              ),
              _buildHorizontalRow(
                title: "Best Sellers",
                products: productProvider.products,
                cartProvider: cartProvider,
                userId: userId,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalRow({
    required String title,
    required List products,
    required CartProvider cartProvider,
    required String? userId,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: products.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _productCard(products[index], cartProvider, userId),
            ),
          ),
        ),
      ],
    );
  }

  Widget _productCard(
    dynamic product,
    CartProvider cartProvider,
    String? userId,
  ) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: product.imageUrl.isNotEmpty
                ? Image.network(
                    product.imageUrl,
                    width: double.infinity,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: double.infinity,
                      height: 120,
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image, size: 40),
                    ),
                  )
                : Container(
                    width: double.infinity,
                    height: 120,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image_not_supported, size: 40),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "₹${product.price}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          onPressed: userId == null
                              ? null
                              : () {
                                  final cartItem = CartModel(
                                    productId: product.id,
                                    name: product.name,
                                    price: product.price,
                                    imageUrl: product.imageUrl,
                                    quantity: 1,
                                  );
                                  cartProvider.addToCart(
                                    userId: userId,
                                    cartItem: cartItem,
                                  );
                                },
                          child: const Text(
                            "ADD",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Chat about product
                    IconButton(
                      tooltip: 'Chat about this product',
                      icon: const Icon(Icons.chat_bubble_outline, color: Colors.indigo),
                      onPressed: userId == null
                          ? null
                          : () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => ChatScreen(adminId: 'admin', productId: product.id),
                              ));
                            },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
