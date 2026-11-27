import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic> stats = {};
  List<dynamic> activities = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchStats();
  }

  Future<void> fetchStats() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse('${getBaseUrl()}/get_admin_stats.php');
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        setState(() {
          stats = data['stats'] ?? {};
          activities = data['activities'] ?? [];
          isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint('Error: $e');
    }
  }

  String _timeAgo(String dateTimeStr) {
    final dt = DateTime.tryParse(dateTimeStr);
    if (dt == null) return dateTimeStr;
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: fetchStats,
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Header
                    const Text(
                      'Dashboard Admin',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kelola PawPals Shelter',
                      style: TextStyle(fontSize: 14, color: AppColors.textMedium),
                    ),
                    const SizedBox(height: 24),

                    // Stats Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _statCard(
                          'Total Hewan',
                          '${stats['total_hewan'] ?? 0}',
                          Icons.pets,
                          AppColors.primary,
                          'Semua hewan di shelter',
                        ),
                        _statCard(
                          'Pengajuan',
                          '${stats['total_pengajuan'] ?? 0}',
                          Icons.assignment,
                          AppColors.success,
                          'Total pengajuan adopsi',
                        ),
                        _statCard(
                          'Adopsi Sukses',
                          '${stats['adopsi_sukses'] ?? 0}',
                          Icons.check_circle,
                          AppColors.warning,
                          'Hewan sudah diadopsi',
                        ),
                        _statCard(
                          'Hewan Tersedia',
                          '${stats['hewan_tersedia'] ?? 0}',
                          Icons.favorite,
                          AppColors.purple,
                          'Siap diadopsi',
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Aktivitas Terbaru
                    const Text(
                      'Aktivitas Terbaru',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 12),
                    activities.isEmpty
                        ? PawCard(
                            child: Column(
                              children: [
                                Icon(Icons.inbox_outlined, size: 48, color: AppColors.textLight),
                                const SizedBox(height: 10),
                                const Text('Belum ada aktivitas', style: TextStyle(color: AppColors.textMedium)),
                              ],
                            ),
                          )
                        : Column(
                            children: activities.map((a) => _activityCard(a)).toList(),
                          ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, String subtitle) {
    return PawCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textLight), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _activityCard(dynamic a) {
    final iconMap = {
      'assignment': Icons.assignment,
      'vaccines': Icons.vaccines,
      'donation': Icons.favorite,
    };
    final colorMap = {
      'primary': AppColors.primary,
      'success': AppColors.success,
      'warning': AppColors.warning,
    };
    final icon = iconMap[a['icon']] ?? Icons.info;
    final color = colorMap[a['color']] ?? AppColors.textMedium;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PawCard(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a['title'] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(_timeAgo(a['time'] ?? ''), style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}