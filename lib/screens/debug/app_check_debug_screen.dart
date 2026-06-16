// App Check debug screen removed — debug helper removed per user request.
// Keeping this file as a placeholder in case you want to re-add debug tooling.
import 'package:flutter/material.dart';

class AppCheckDebugScreen extends StatelessWidget {
  const AppCheckDebugScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debug removed')),
      body: const Center(
        child: Text('App Check debug UI has been removed.'),
      ),
    );
  }
}
