import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/admin/admin_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    /// 🔄 Still checking auth state
    if (auth.isCheckingAuth) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    /// ❌ Not logged in
    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    /// ⚠️ Logged in BUT userModel not ready yet
    if (auth.user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    /// ✅ FINAL NAVIGATION
    if (auth.user!.role == "admin") {
      return const AdminDashboard();
    }

    return const HomeScreen();
  }
}