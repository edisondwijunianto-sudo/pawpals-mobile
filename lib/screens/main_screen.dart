import 'package:flutter/material.dart';
import 'user_dashboard_screen.dart';
import 'home_screen.dart';
import 'my_pets_screen.dart';
import 'profile_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_pets_screen.dart';
import 'admin_adoptions_screen.dart';
import 'admin_profile_screen.dart'; // ✅ TAMBAH INI

class MainScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  bool get _isAdmin => widget.user['role'] == 'admin';

  List<Widget> get _screens {
    if (_isAdmin) {
      return [
        const AdminDashboardScreen(),
        const AdminPetsScreen(),
        const AdminAdoptionsScreen(),
        AdminProfileScreen(user: widget.user), // ✅ GANTI INI
      ];
    } else {
      return [
        UserDashboardScreen(user: widget.user),
        HomeScreen(user: widget.user),
        MyPetsScreen(user: widget.user),
        ProfileScreen(user: widget.user),
      ];
    }
  }

  List<BottomNavigationBarItem> get _navItems {
    if (_isAdmin) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.pets_outlined),
          activeIcon: Icon(Icons.pets),
          label: 'Hewan',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_outlined),
          activeIcon: Icon(Icons.assignment),
          label: 'Pengajuan',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ];
    } else {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.pets_outlined),
          activeIcon: Icon(Icons.pets),
          label: 'Adopsi',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border),
          activeIcon: Icon(Icons.favorite),
          label: 'Rawat',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D3748).withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFFF6B4A),
          unselectedItemColor: const Color(0xFF59413C).withValues(alpha: 0.5),
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: _navItems,
        ),
      ),
    );
  }
}