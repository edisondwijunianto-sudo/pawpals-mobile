import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';
import 'edit_profile_screen.dart';
import 'my_pets_screen.dart';
import 'adoption_history_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic> stats = {'hewan': 0, 'adopsi': 0, 'favorit': 0};

  @override
  void initState() {
    super.initState();
    fetchStats();
  }

  Future<void> fetchStats() async {
    try {
      final url = Uri.parse('${getBaseUrl()}/get_user_stats.php?user_id=${widget.user['id']}');
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        setState(() => stats = data);
      }
    } catch (e) { debugPrint('Stats error: $e'); }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Akun?'),
        content: const Text('Yakin ingin keluar dari PawPals?'),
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

  @override
  Widget build(BuildContext context) {
    final name = widget.user['name'] ?? 'Pengguna';
    final email = widget.user['email'] ?? '';
    final role = widget.user['role'] ?? 'user';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== HEADER PROFIL (CENTER) =====
              PawCard(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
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
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: role == 'admin' ? AppColors.purple.withValues(alpha: 0.12) : AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            role == 'admin' ? Icons.verified_user : Icons.pets,
                            size: 14,
                            color: role == 'admin' ? AppColors.purple : AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            role == 'admin' ? 'Administrator' : 'Adopter',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: role == 'admin' ? AppColors.purple : AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ===== STATISTIK REAL =====
              Row(
                children: [
                  _statBox(stats['hewan'] ?? 0, 'Hewan', Icons.pets, AppColors.primary),
                  const SizedBox(width: 12),
                  _statBox(stats['adopsi'] ?? 0, 'Adopsi', Icons.check_circle, AppColors.success),
                  const SizedBox(width: 12),
                  _statBox(stats['favorit'] ?? 0, 'Favorit', Icons.favorite, AppColors.pink),
                ],
              ),
              const SizedBox(height: 24),

              // ===== MENU =====
              const Text('Menu Akun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              const SizedBox(height: 12),
              PawCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _menuRow(Icons.person_outline, 'Edit Profil', 'Ubah data pribadi', AppColors.info, () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(user: widget.user)));
                      fetchStats();
                    }),
                    const Divider(height: 1, indent: 56),
                    _menuRow(Icons.pets, 'Hewan Saya', 'Kelola peliharaanmu', AppColors.primary, () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => MyPetsScreen(user: widget.user)));
                    }),
                    const Divider(height: 1, indent: 56),
                    _menuRow(Icons.assignment_outlined, 'Pengajuan Adopsi', 'Lihat status adopsi', AppColors.success, () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => AdoptionHistoryScreen(user: widget.user, filter: 'all')));
                    }),
                    const Divider(height: 1, indent: 56),
                    _menuRow(Icons.history, 'Riwayat Adopsi', 'Hewan yang pernah diadopsi', AppColors.purple, () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => AdoptionHistoryScreen(user: widget.user, filter: 'done')));
                    }),
                    const Divider(height: 1, indent: 56),
                    _menuRow(Icons.settings, 'Pengaturan', 'Notifikasi & privasi', AppColors.textMedium, () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                    }),
                    const Divider(height: 1, indent: 56),
                    _menuRow(Icons.help_outline, 'Bantuan', 'FAQ & kontak', AppColors.warning, () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ===== LOGOUT =====
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _logout,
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
                      Text('Keluar dari Akun', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 15)),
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

  Widget _statBox(int value, String label, IconData icon, Color color) {
    return Expanded(
      child: PawCard(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text('$value', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
          ],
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
              width: 40, height: 40,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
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
}