import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

class AppCheckDebugScreen extends StatefulWidget {
  const AppCheckDebugScreen({super.key});

  @override
  State<AppCheckDebugScreen> createState() => _AppCheckDebugScreenState();
}

class _AppCheckDebugScreenState extends State<AppCheckDebugScreen> {
  String _token = 'Fetching...';

  @override
  void initState() {
    super.initState();
    _fetchToken();
  }

  Future<void> _fetchToken() async {
    try {
      // Fetch cached token by default to avoid hitting refresh rate limits.
      final token = await FirebaseAppCheck.instance.getToken(false);
      setState(() {
        _token = token ?? 'No token available';
      });
    } catch (e) {
      setState(() {
        _token = 'Error fetching token: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App Check Debug Token'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'If you are testing locally, register this debug token in Firebase Console → App Check → Add debug token.',
            ),
            const SizedBox(height: 16),
            SelectableText(_token),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                // Try a forced refresh but handle rate limiting errors gracefully.
                try {
                  final refreshed = await FirebaseAppCheck.instance.getToken(true);
                  setState(() {
                    _token = refreshed ?? 'No token available after refresh';
                  });
                } catch (e) {
                  final msg = e.toString();
                  setState(() {
                    _token = 'Refresh failed: $msg';
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Could not refresh token. If you see "Too many attempts" wait a few minutes or restart the app, then try again.',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Force Refresh Token'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _token));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Token copied to clipboard')));
              },
              child: const Text('Copy Token'),
            ),
          ],
        ),
      ),
    );
  }
}
