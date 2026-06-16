import 'dart:ui';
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

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late List<Widget> _screens;
  late AnimationController _scrollNavController;

  @override
  void initState() {
    super.initState();
    _scrollNavController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), value: 1.0);
    
    _screens = [
      const SizedBox.shrink(),
      OrderScreen(onContinueShopping: () => setState(() => _selectedIndex = 0)),
      const ChatScreen(adminId: 'admin', bottomPadding: 100),
      const ProfileScreen(),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final cartProvider = Provider.of<CartProvider>(context, listen: false);

      productProvider.loadProducts();

      final userId = authProvider.user?.uid;
      if (userId != null) {
        cartProvider.listenToCart(userId);
      }
    });
  }

  @override
  void dispose() {
    _scrollNavController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      extendBody: true, // Allows content to sit behind the floating navbar
      body: Stack(
        children: [
          _selectedIndex == 0 ? _buildStorefront() : _screens[_selectedIndex],
          
          // FLOATING ANIMATED NAVIGATION BAR
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSlide(
              offset: isKeyboardVisible ? const Offset(0, 2) : const Offset(0, 0),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: isKeyboardVisible ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(35),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _navItem(0, Icons.grid_view_rounded, 'Home'),
                          _navItem(1, Icons.shopping_bag_rounded, 'Orders'),
                          _navItem(2, Icons.forum_rounded, 'Chat'),
                          _navItem(3, Icons.person_rounded, 'Profile'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 2 && Provider.of<AuthProvider>(context, listen: false).user == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to access chat')));
          return;
        }
        setState(() => _selectedIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 8, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF000000) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.grey.shade400, size: 24),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildStorefront() {
    final productProvider = context.watch<ProductProvider>();
    final cartProvider = context.watch<CartProvider>();
    final authProvider = context.watch<AuthProvider>();
    final userId = authProvider.user?.uid;

    final banners = [
      'https://images.unsplash.com/photo-1441986300917-64674bd600d8?q=80&w=1000&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1483985988355-763728e1935b?q=80&w=1000&auto=format&fit=crop',
    ];

    final categories = [
      {'name': 'Trendy', 'icon': Icons.local_fire_department_rounded},
      {'name': 'Casual', 'icon': Icons.checkroom_rounded},
      {'name': 'Tech', 'icon': Icons.headset_rounded},
      {'name': 'Living', 'icon': Icons.chair_rounded},
      {'name': 'Beauty', 'icon': Icons.face_retouching_natural_rounded},
    ];

    return CustomScrollView(
      slivers: [
        // SLEEK HERO APP BAR
        SliverAppBar(
          expandedHeight: 120,
          floating: true,
          pinned: true,
          backgroundColor: const Color(0xFFF7F8FA),
          elevation: 0,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
            title: Text(
              "Discover",
              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 28, letterSpacing: -1),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0, top: 8),
              child: GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, color: Colors.black87),
                      if (cartProvider.totalItems > 0)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ANIMATED SEARCH BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: TextField(
                    onChanged: productProvider.searchProducts,
                    decoration: const InputDecoration(
                      hintText: "Search for anything...",
                      hintStyle: TextStyle(color: Colors.black38, fontSize: 15),
                      prefixIcon: Icon(Icons.search_rounded, color: Colors.black54),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // PAGEVIEW CAROUSEL
              SizedBox(
                height: 180,
                child: PageView.builder(
                  controller: PageController(viewportFraction: 0.88),
                  itemCount: banners.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        image: DecorationImage(image: NetworkImage(banners[index]), fit: BoxFit.cover),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 8))],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withOpacity(0.6), Colors.transparent]),
                        ),
                        padding: const EdgeInsets.all(24),
                        alignment: Alignment.bottomLeft,
                        child: const Text('New \nCollection', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.1)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),

              // CATEGORIES
              SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  itemBuilder: (_, index) {
                    final cat = categories[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
                            ),
                            child: Icon(cat['icon'] as IconData, color: Colors.black87),
                          ),
                          const SizedBox(height: 8),
                          Text(cat['name'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // TRENDING GRID
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Trending Now', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    Text('See All', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
                  ],
                ),
              ),
            ],
          ),
        ),

        // STAGGERED PRODUCT GRID REPLACEMENT
        SliverPadding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 120), // Padding for bottom nav
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 16,
              childAspectRatio: 0.65, // Taller premium cards
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final products = productProvider.products;
                if (index >= products.length) return null;
                return _premiumProductCard(products[index], cartProvider, userId);
              },
              childCount: productProvider.products.length,
            ),
          ),
        ),
      ],
    );
  }

  // ADVANCED PRODUCT CARD
  Widget _premiumProductCard(dynamic product, CartProvider cartProvider, String? userId) {
    return GestureDetector(
      onTap: () => _showProductDetailsPopup(context, product, cartProvider, userId),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE SECTION
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Hero(
                    tag: 'product_img_${product.id}',
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                      child: product.imageUrl.isNotEmpty
                          ? Image.network(product.imageUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade100, child: const Icon(Icons.broken_image, color: Colors.grey)))
                          : Container(color: Colors.grey.shade100, child: const Icon(Icons.image_not_supported, color: Colors.grey)),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_border_rounded, size: 16, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
            // DETAILS SECTION
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, height: 1.2),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "\$${product.price}",
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        GestureDetector(
                          onTap: userId == null ? null : () {
                            cartProvider.addToCart(
                              userId: userId,
                              cartItem: CartModel(productId: product.id, name: product.name, price: product.price, imageUrl: product.imageUrl, quantity: 1),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} added!'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating));
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                            child: const Icon(Icons.add, color: Colors.white, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BOTTOM SHEET POPUP FOR PRODUCT DETAILS
  void _showProductDetailsPopup(BuildContext context, dynamic product, CartProvider cartProvider, String? userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ListView(
                    controller: controller,
                    padding: const EdgeInsets.only(top: 24, bottom: 40),
                    children: [
                      // DRAG HANDLE
                      Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
                      const SizedBox(height: 20),
                      
                      // HERO IMAGE
                      Hero(
                         tag: 'product_img_${product.id}',
                         child: Container(
                           height: 350,
                           width: double.infinity,
                           margin: const EdgeInsets.symmetric(horizontal: 24),
                           decoration: BoxDecoration(
                             borderRadius: BorderRadius.circular(30),
                             image: DecorationImage(image: NetworkImage(product.imageUrl), fit: BoxFit.cover),
                             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
                           )
                         ),
                      ),
                      const SizedBox(height: 32),
                      
                      // TITLE & PRICE
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.2))),
                            const SizedBox(width: 16),
                            Text("\$${product.price}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.black)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // DESCRIPTION
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          product.description ?? "Experience premium quality with our beautifully crafted product. Designed to perfection with high-end materials.",
                          style: TextStyle(fontSize: 15, color: Colors.grey.shade600, height: 1.5, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(height: 48),

                      // ACTION BUTTONS
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            // CHAT BUTTON
                            InkWell(
                              onTap: userId == null ? null : () {
                                Navigator.pop(context); // Close sheet
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => ChatScreen(adminId: (product.vendorId != null && product.vendorId.isNotEmpty) ? product.vendorId : 'admin', productId: product.id),
                                ));
                              },
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300, width: 2), borderRadius: BorderRadius.circular(20)),
                                child: const Icon(Icons.chat_bubble_outline_rounded, size: 28),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // ADD TO CART BUTTON
                            Expanded(
                              child: InkWell(
                                onTap: userId == null ? null : () {
                                  cartProvider.addToCart(
                                    userId: userId,
                                    cartItem: CartModel(productId: product.id, name: product.name, price: product.price, imageUrl: product.imageUrl, quantity: 1),
                                  );
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to bag!'), behavior: SnackBarBehavior.floating));
                                },
                                child: Container(
                                  height: 60,
                                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]),
                                  alignment: Alignment.center,
                                  child: const Text('Add to Bag', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
