import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifPush = true;
  bool notifEmail = false;
  bool notifReminder = true;
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pengaturan'), backgroundColor: AppColors.background, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Notifikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          PawCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _switchTile('Notifikasi Push', 'Pemberitahuan langsung di aplikasi', Icons.notifications, notifPush, (v) => setState(() => notifPush = v)),
                const Divider(height: 1, indent: 56),
                _switchTile('Notifikasi Email', 'Kirim ringkasan via email', Icons.email, notifEmail, (v) => setState(() => notifEmail = v)),
                const Divider(height: 1, indent: 56),
                _switchTile('Pengingat Jadwal', 'Ingatkan jadwal vaksin & grooming', Icons.alarm, notifReminder, (v) => setState(() => notifReminder = v)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Tampilan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          PawCard(
            padding: EdgeInsets.zero,
            child: _switchTile('Mode Gelap', 'Tema gelap untuk malam hari', Icons.dark_mode, darkMode, (v) => setState(() => darkMode = v)),
          ),
          const SizedBox(height: 24),
          const Text('Versi Aplikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          PawCard(
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primary),
                const SizedBox(width: 12),
                const Expanded(child: Text('PawPals v1.0.0', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark))),
                Text('Build 2026', style: TextStyle(fontSize: 12, color: AppColors.textLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchTile(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textDark)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
      secondary: Icon(icon, color: AppColors.primary),
    );
  }
}