import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/theme_provider.dart';
import 'core/theme/app_theme.dart';
import 'services/notification_service.dart';

import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/admin/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Initialize Firebase App Check. Use debug providers for development.
  // Replace with Play Integrity / DeviceCheck / App Attest in production.
  // App Check: only activate debug providers during local debug builds.
  // Disabling App Check in release avoids native integration issues while
  // debugging authentication flows. Enable and configure App Check in
  // production per Firebase docs when ready.
  // if (kDebugMode) {
  //   try {
  //     await FirebaseAppCheck.instance.activate(
  //       androidProvider: AndroidProvider.debug,
  //       appleProvider: AppleProvider.debug,
  //     );
  //   } catch (e, st) {
  //     print('Firebase App Check activation failed: $e\n$st');
  //   }
  // }

  // Ensure FirebaseAuth sends a non-null locale header. Use platform locale if available.
  try {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
  final languageCode = locale.languageCode;
  final code = languageCode.isNotEmpty ? languageCode : 'en';
  fb_auth.FirebaseAuth.instance.setLanguageCode(code);
  } catch (e) {
    // ignore: avoid_print
    print('Could not set FirebaseAuth language code: $e');
  }
  // Do NOT await NotificationService.init here. Initializing after the
  // app starts avoids blocking the UI or causing input pauses on slow
  // devices. The service is initialized again in MyApp.initState().
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Initialize notification service after the app has started to avoid
    // native plugin attach issues that can cause crashes on some platforms.
    // We do not await here to avoid blocking UI startup.
    NotificationService().init().catchError((e) {
      // ignore: avoid_print
      print('NotificationService.init failed during app init: $e');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        /// Auth
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        /// Products
        ChangeNotifierProvider(create: (_) => ProductProvider()),

        /// Cart
        ChangeNotifierProvider(create: (_) => CartProvider()),

        /// Orders
        ChangeNotifierProvider(create: (_) => OrderProvider()),

        /// Theme
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: "Mobile Cart",

            theme: AppTheme.lightTheme,
            darkTheme: ThemeData.dark(),
            themeMode: themeProvider.themeMode,

            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}


/// 🔥 Auth Wrapper (Auto Login Handler)
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    /// 🔄 Still checking auth state
    if (auth.isCheckingAuth) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Checking Auth State..."),
            ],
          ),
        ),
      );
    }

    /// ❌ Not logged in
    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    /// ⚠️ Logged in BUT userModel not ready yet
    if (auth.user == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Loading User Profile..."),
            ],
          ),
        ),
      );
    }

    /// ✅ FINAL NAVIGATION
    if (auth.user!.role == "admin") {
      return const AdminDashboard(); // import this
    }

    return const HomeScreen();
  }
}
