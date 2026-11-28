import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';
import 'admin_pets_screen.dart';
import 'admin_adoptions_screen.dart';
import 'admin_bookings_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic> stats = {};
  List<dynamic> activities = [];
  List<dynamic> bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAll();
  }

  Future<void> fetchAll() async {
    setState(() => isLoading = true);
    try {
      final results = await Future.wait([
        http.get(Uri.parse('${getBaseUrl()}/get_admin_stats.php')),
        http.get(Uri.parse('${getBaseUrl()}/get_admin_bookings.php')),
      ]);

      if (!mounted) return;

      final statsData = jsonDecode(results[0].body);
      final bookingsData = jsonDecode(results[1].body);

      setState(() {
        stats = statsData['stats'] ?? {};
        activities = statsData['activities'] ?? [];
        bookings = bookingsData['data'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint('Error: $e');
    }
  }

  // ✅ Hitung booking per status (client-side)
  int _countByStatus(String status) =>
      bookings.where((b) => (b['status'] ?? '') == status).length;

  String _timeAgo(String dateTimeStr) {
    final dt = DateTime.tryParse(dateTimeStr);
    if (dt == null) return dateTimeStr;
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  ({int cols, double ratio}) _grid(double width, double desiredH,
      {int maxCols = 4}) {
    final cols = width > 1100 ? maxCols : width > 750 ? maxCols - 1 : 2;
    final cardW = (width - 40 - 12.0 * (cols - 1)) / cols;
    return (cols: cols, ratio: cardW / desiredH);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final statGrid = _grid(w, 110, maxCols: 4);
    final menuGrid = _grid(w, 90, maxCols: 4);

    final totalBooking = bookings.length;
    final pendingBooking = _countByStatus('Pending');
    final progressBooking = _countByStatus('In Progress');
    final doneBooking = _countByStatus('Completed');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: fetchAll,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  // ===== HEADER GREETING =====
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A1B9A), Color(0xFF9C27B0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6A1B9A).withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                          ),
                          child: const Center(
                            child: Icon(Icons.verified_user, color: Colors.white, size: 30),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Selamat Datang, Admin! 👑',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text('Kelola PawPals Shelter secara real-time',
                                  style: TextStyle(color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Administrator',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ===== STATISTIK UTAMA =====
                  const Text('Statistik Shelter',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: statGrid.cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: statGrid.ratio,
                    children: [
                      _statCard('Total Hewan', '${stats['total_hewan'] ?? 0}',
                          Icons.pets, AppColors.primary),
                      _statCard('Pengajuan', '${stats['total_pengajuan'] ?? 0}',
                          Icons.assignment, AppColors.success),
                      _statCard('Adopsi Sukses', '${stats['adopsi_sukses'] ?? 0}',
                          Icons.check_circle, AppColors.info),
                      _statCard('Tersedia', '${stats['hewan_tersedia'] ?? 0}',
                          Icons.favorite, AppColors.purple),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ===== RINGKASAN BOOKING =====
                  const Text('Ringkasan Booking Perawatan',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: statGrid.cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: statGrid.ratio,
                    children: [
                      _statCard('Total Booking', '$totalBooking',
                          Icons.event_note, AppColors.primary),
                      _statCard('Pending', '$pendingBooking',
                          Icons.hourglass_empty, AppColors.warning),
                      _statCard('Dikerjakan', '$progressBooking',
                          Icons.autorenew, AppColors.purple),
                      _statCard('Selesai', '$doneBooking',
                          Icons.task_alt, AppColors.success),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ===== MENU MANAJEMEN =====
                  const Text('Menu Manajemen',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: menuGrid.cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: menuGrid.ratio,
                    children: [
                      _menuCard('Kelola Hewan', 'Tambah / Edit / Hapus',
                          Icons.pets, AppColors.primary, () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AdminPetsScreen()));
                      }),
                      _menuCard('Kelola Pengajuan', 'Approve / Reject adopsi',
                          Icons.assignment, AppColors.success, () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AdminAdoptionsScreen()));
                      }),
                      _menuCard('Kelola Booking', 'Update status layanan',
                          Icons.event_note, AppColors.purple, () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AdminBookingsScreen()));
                      }),
                      _menuCard('Laporan', 'Statistik & export data',
                          Icons.analytics, AppColors.info, () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Fitur Laporan segera hadir!')),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ===== AKTIVITAS TERBARU =====
                  const Text('Aktivitas Terbaru',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),
                  activities.isEmpty
                      ? PawCard(
                          child: Column(
                            children: [
                              Icon(Icons.inbox_outlined,
                                  size: 44, color: AppColors.textLight),
                              const SizedBox(height: 10),
                              const Text('Belum ada aktivitas',
                                  style: TextStyle(color: AppColors.textMedium)),
                            ],
                          ),
                        )
                      : Column(
                          children: activities.map((a) => _activityCard(a)).toList(),
                        ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  // ===== STAT CARD (compact) =====
  Widget _statCard(String label, String value, IconData icon, Color color) {
    return PawCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMedium)),
                const SizedBox(height: 6),
                Text(value,
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: color)),
              ],
            ),
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
        ],
      ),
    );
  }

  // ===== MENU CARD =====
  Widget _menuCard(
      String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return PawCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textMedium),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: color, size: 20),
        ],
      ),
    );
  }

  // ===== ACTIVITY CARD =====
  Widget _activityCard(dynamic a) {
    final iconMap = {
      'assignment': Icons.assignment,
      'vaccines': Icons.vaccines,
      'donation': Icons.favorite,
      'booking': Icons.event_note,
    };
    final colorMap = {
      'primary': AppColors.primary,
      'success': AppColors.success,
      'warning': AppColors.warning,
      'purple': AppColors.purple,
    };
    final icon = iconMap[a['icon']] ?? Icons.info;
    final color = colorMap[a['color']] ?? AppColors.textMedium;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PawCard(
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a['title'] ?? '',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(_timeAgo(a['time'] ?? ''),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textLight)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}