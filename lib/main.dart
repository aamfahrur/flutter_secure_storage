import 'package:flutter/material.dart';

import 'secure_storage_page.dart';

void main() {
  // Wajib dipanggil sebelum memakai plugin yang berbasis platform channel.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Storage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const SecureStoragePage(),
    );
  }
}
