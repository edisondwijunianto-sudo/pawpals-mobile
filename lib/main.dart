import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() => runApp(const PawPalsApp());

class PawPalsApp extends StatelessWidget {
  const PawPalsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawPals',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFDFBF7),
        primaryColor: const Color(0xFFFF6B4A),
      ),
      home: const LoginScreen(),
    );
  }
}