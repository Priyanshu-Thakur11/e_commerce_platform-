import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_app_check/firebase_app_check.dart';

import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/theme_provider.dart';
import 'core/theme/app_theme.dart';
import 'services/notification_service.dart';

import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Initialize Firebase App Check. Use debug providers for development.
  // Replace with Play Integrity / DeviceCheck / App Attest in production.
  try {
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.debug,
    );
  } catch (e, st) {
    // Log the activation error so we know why App Check couldn't be enabled.
    // This helps diagnose missing platform setup or incompatible plugin versions.
    // ignore: avoid_print
    print('Firebase App Check activation failed: $e\n$st');
  }

  // For debug: attempt to fetch a debug App Check token so you can register it
  // in the Firebase Console (Console > App Check > your app > Add debug token).
  // This prints the debug token to the console so you can copy it.
  try {
    // Use cached token if available to avoid forcing token refresh (rate limits).
    final debugToken = await FirebaseAppCheck.instance.getToken(false);
    // ignore: avoid_print
    print('App Check debug token (cached): $debugToken');
  } catch (e) {
    // ignore: avoid_print
    print('Could not fetch App Check debug token: $e');
  }

  // Ensure FirebaseAuth sends a non-null locale header. Use platform locale if available.
  try {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    fb_auth.FirebaseAuth.instance.setLanguageCode(locale.languageCode);
  } catch (e) {
    // ignore: avoid_print
    print('Could not set FirebaseAuth language code: $e');
  }
  // initialize notifications (non-fatal)
  try {
    await NotificationService().init();
  } catch (_) {}
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (authProvider.user != null) {
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}
