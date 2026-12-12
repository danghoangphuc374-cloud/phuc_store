
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PhucStoreApp());
}

class PhucStoreApp extends StatelessWidget {
  const PhucStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Phuc Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
