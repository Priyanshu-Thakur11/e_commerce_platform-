import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../orders/orders_screen.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF7F8FA),
        body: Center(child: Text("Secure login required to view dashboard", style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600))),
      );
    }

    // Determine initials
    String initial = "U";
    if (user.name.isNotEmpty) {
      initial = user.name[0].toUpperCase();
    } else if (user.email.isNotEmpty) {
      initial = user.email[0].toUpperCase();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7F8FA),
        title: const Text('My Profile', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: -0.5)),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 24, bottom: 120, left: 24, right: 24),
        child: Column(
          children: [
            // MASSIVE PREMIUM AVATAR (Interactive)
            Center(
              child: GestureDetector(
                onTap: () async {
                  if (authProvider.isLoading) return;
                  try {
                    final picker = ImagePicker();
                    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                    if (file != null) {
                      final success = await authProvider.uploadProfilePicture(File(file.path));
                      if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authProvider.lastError ?? 'Upload failed')));
                      }
                    }
                  } catch (e) {
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                },
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    image: (user.imageUrl != null && user.imageUrl!.isNotEmpty)
                        ? DecorationImage(image: NetworkImage(user.imageUrl!), fit: BoxFit.cover)
                        : null,
                    gradient: (user.imageUrl == null || user.imageUrl!.isEmpty)
                        ? LinearGradient(
                            colors: _getAvatarGradient(user.uid),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    boxShadow: [
                      BoxShadow(color: _getAvatarGradient(user.uid)[0].withOpacity(0.4), blurRadius: 25, offset: const Offset(0, 12)),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (user.imageUrl == null || user.imageUrl!.isEmpty)
                        Text(initial, style: const TextStyle(fontSize: 54, color: Colors.white, fontWeight: FontWeight.w800)),
                      
                      // Loading overlay
                      if (authProvider.isLoading)
                        Container(
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                          child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                        ),
                        
                      // Camera badge icon at the bottom right
                      if (!authProvider.isLoading)
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.black87, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                            child: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 16),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // WELCOME TEXT
            Text("Welcome back,", style: TextStyle(fontSize: 16, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(user.name.isNotEmpty ? user.name : "Premium Member", style: const TextStyle(fontSize: 26, color: Colors.black87, fontWeight: FontWeight.w800)),
            const SizedBox(height: 48),

            // SETTINGS PANELS
            _buildSettingTile(
              context,
              icon: Icons.person_outline_rounded,
              title: "Full Name",
              subtitle: user.name.isNotEmpty ? user.name : "Not set",
              iconBgColor: Colors.blue.shade50,
              iconColor: Colors.blue.shade700,
            ),
            const SizedBox(height: 16),
            _buildSettingTile(
              context,
              icon: Icons.email_outlined,
              title: "Email Address",
              subtitle: user.email,
              iconBgColor: Colors.purple.shade50,
              iconColor: Colors.purple.shade700,
            ),
            const SizedBox(height: 16),
            _buildSettingTile(
              context,
              icon: Icons.inventory_2_outlined,
              title: "My Orders",
              subtitle: "Track your luxury purchases",
              iconBgColor: Colors.orange.shade50,
              iconColor: Colors.orange.shade700,
              isAction: true,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderScreen())),
            ),
            const SizedBox(height: 48),

            // THEMED LOGOUT BUTTON
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () async {
                await authProvider.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.red.shade100, width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded, color: Colors.red.shade700, size: 24),
                    const SizedBox(width: 12),
                    Text("Secure Logout", style: TextStyle(color: Colors.red.shade700, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, {
    required IconData icon, 
    required String title, 
    required String subtitle, 
    required Color iconBgColor, 
    required Color iconColor, 
    bool isAction = false, 
    VoidCallback? onTap
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 6),
                  Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            if (isAction)
              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey.shade300),
          ],
        ),
      ),
    );
  }

  // Consistent gradient based on ID
  List<Color> _getAvatarGradient(String id) {
    int hash = id.hashCode.abs();
    List<List<Color>> gradients = [
      [const Color(0xFFF2709C), const Color(0xFFFF9472)], // Coral
      [const Color(0xFF4776E6), const Color(0xFF8E54E9)], // Blue/Purple
      [const Color(0xFF00B4DB), const Color(0xFF0083B0)], // Aqua
      [const Color(0xFF1D976C), const Color(0xFF93F9B9)], // Green
      [const Color(0xFF141E30), const Color(0xFF243B55)], // Midnight
      [const Color(0xFF8A2387), const Color(0xFFE94057), const Color(0xFFF27121)], // Sunset
    ];
    return gradients[hash % gradients.length];
  }
}
