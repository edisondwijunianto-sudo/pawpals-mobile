import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const PawPalsApp());
}

class PawPalsApp extends StatefulWidget {
  const PawPalsApp({super.key});

  @override
  State<PawPalsApp> createState() => _PawPalsAppState();
}

class _PawPalsAppState extends State<PawPalsApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawPals',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: LoginScreen(onThemeToggle: toggleTheme), // ✅ Kirim toggleTheme ke LoginScreen
    );
  }
}