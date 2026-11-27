import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import 'login_screen.dart';

class AdminProfileScreen extends StatelessWidget {
  final Map<String, dynamic> user;
  const AdminProfileScreen({super.key, required this.user});

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Akun?'),
        content: const Text('Yakin ingin keluar dari PawPals Admin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Keluar', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String fitur) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Fitur $fitur segera hadir!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = user['name'] ?? 'Admin';
    final email = user['email'] ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'A';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== HEADER PROFIL ADMIN =====
              PawCard(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.purple, Color(0xFF9C27B0)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(email, style: const TextStyle(fontSize: 13, color: AppColors.textMedium)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.purple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_user, size: 14, color: AppColors.purple),
                          SizedBox(width: 4),
                          Text(
                            'Administrator',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.purple),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ===== MENU ADMIN =====
              const Text(
                'Menu Admin',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 12),
              PawCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _menuRow(
                      Icons.dashboard,
                      'Dashboard',
                      'Lihat statistik shelter',
                      AppColors.primary,
                      () => _showComingSoon(context, 'Dashboard'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _menuRow(
                      Icons.pets,
                      'Kelola Hewan',
                      'Tambah, edit, hapus hewan',
                      AppColors.success,
                      () => _showComingSoon(context, 'Kelola Hewan'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _menuRow(
                      Icons.assignment,
                      'Kelola Pengajuan',
                      'Approve/reject adopsi',
                      AppColors.warning,
                      () => _showComingSoon(context, 'Kelola Pengajuan'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _menuRow(
                      Icons.people,
                      'Kelola User',
                      'Lihat daftar pengguna',
                      AppColors.info,
                      () => _showComingSoon(context, 'Kelola User'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _menuRow(
                      Icons.analytics,
                      'Laporan',
                      'Statistik & export data',
                      AppColors.purple,
                      () => _showComingSoon(context, 'Laporan'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _menuRow(
                      Icons.settings,
                      'Pengaturan',
                      'Konfigurasi sistem',
                      AppColors.textMedium,
                      () => _showComingSoon(context, 'Pengaturan'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ===== INFO SISTEM =====
              const Text(
                'Info Sistem',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 12),
              PawCard(
                child: Column(
                  children: [
                    _infoRow('Versi Aplikasi', 'PawPals v1.0.0'),
                    const Divider(height: 1),
                    _infoRow('Build', '2026.11.27'),
                    const Divider(height: 1),
                    _infoRow('Database', 'MySQL (db_pawpals)'),
                    const Divider(height: 1),
                    _infoRow('API Endpoint', 'localhost/api_pawpals'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ===== LOGOUT =====
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _logout(context),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, color: AppColors.danger, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Keluar dari Akun Admin',
                        style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuRow(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMedium)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
        ],
      ),
    );
  }
}