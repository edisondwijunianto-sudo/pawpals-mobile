import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';
import 'home_screen.dart';
import 'my_pets_screen.dart';
import 'booking_screen.dart'; // ✅ TAMBAH INI

class UserDashboardScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const UserDashboardScreen({super.key, required this.user});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  int _currentBanner = 0;
  final PageController _pageController = PageController();
  Timer? _timer;

  // ===== BANNER PREMIUM =====
  final List<Map<String, dynamic>> banners = [
    {
      'title': 'Temukan Sahabat\nBaru Anda! 🐾',
      'subtitle': '25+ hewan lucu menunggu untuk diadopsi hari ini',
      'badge': '🔥 HOT',
      'cta': 'Mulai Adopsi',
      'emoji': '🐱',
      'c1': AppColors.primary,
      'c2': AppColors.primaryLight,
      'accent': AppColors.primaryDark,
      'icon': Icons.pets,
      'target': 'adopsi',
    },
    {
      'title': 'Jaga Kesehatan\nHewanmu 💝',
      'subtitle': 'Pantau jadwal vaksin, grooming & check-up rutin',
      'badge': '💚 CARE',
      'cta': 'Lihat Jadwal',
      'emoji': '🩺',
      'c1': AppColors.success,
      'c2': const Color(0xFF68D391),
      'accent': const Color(0xFF276749),
      'icon': Icons.favorite,
      'target': 'rawat',
    },
    {
      'title': 'Booking Perawatan\nSekarang! ⭐',
      'subtitle': 'Vaksin, Grooming, Check-up dengan 1 klik',
      'badge': '✨ NEW',
      'cta': 'Booking Sekarang',
      'emoji': '📅',
      'c1': AppColors.purple,
      'c2': const Color(0xFF9C27B0),
      'accent': const Color(0xFF6A1B9A),
      'icon': Icons.event,
      'target': 'booking',
    },
  ];

  // ===== DATA REAL DARI DATABASE =====
  Map<String, dynamic> dashboardData = {
    'hewan_count': 0,
    'hewan_names': [],
    'jadwal_count': 0,
    'jadwal_next_label': '',
    'upcoming': [],
  };
  bool _loadingData = true;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() => _currentBanner = _pageController.page!.round());
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_currentBanner + 1) % banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    setState(() => _loadingData = true);
    try {
      final url = Uri.parse(
          '${getBaseUrl()}/get_dashboard.php?user_id=${widget.user['id']}');
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        setState(() {
          dashboardData = data;
          _loadingData = false;
        });
      } else {
        if (!mounted) return;
        setState(() => _loadingData = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingData = false);
      debugPrint('Dashboard error: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _showComingSoon(String f) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Fitur $f segera hadir!'),
      backgroundColor: AppColors.textDark,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
    ));
  }

  String _relativeDate(String dateStr) {
    final d = DateTime.tryParse(dateStr);
    if (d == null) return dateStr;
    final diff = d.difference(DateTime.now()).inDays;
    if (diff < 0) return 'Terlewat';
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Besok';
    if (diff < 7) return '$diff hari lagi';
    if (diff < 30) return '${(diff / 7).round()} minggu lagi';
    return '${(diff / 30).round()} bulan lagi';
  }

  (IconData, Color) _careMeta(String type) {
    switch (type.toLowerCase()) {
      case 'vaksin':
        return (Icons.vaccines, AppColors.pink);
      case 'grooming':
        return (Icons.content_cut, AppColors.purple);
      case 'check-up':
        return (Icons.medical_services, AppColors.info);
      default:
        return (Icons.event, AppColors.primary);
    }
  }

  ({int cols, double ratio}) _grid(double width, double desiredH,
      {int maxCols = 4}) {
    final cols = width > 1100 ? maxCols : width > 750 ? maxCols - 1 : 2;
    final cardW = (width - 40 - 12.0 * (cols - 1)) / cols;
    return (cols: cols, ratio: cardW / desiredH);
  }

  void _navigateBanner(String target) {
    switch (target) {
      case 'adopsi':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => HomeScreen(user: widget.user)));
        break;
      case 'rawat':
      case 'tips':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => MyPetsScreen(user: widget.user)));
        break;
      case 'booking': // ✅ TAMBAH INI
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => BookingScreen(user: widget.user)));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final layanan = _grid(w, 140);
    final upcoming = (dashboardData['upcoming'] as List?) ?? [];
    final hewanNames = (dashboardData['hewan_names'] as List?) ?? [];
    final hewanSub =
        hewanNames.isEmpty ? 'Belum ada hewan' : hewanNames.join(' & ');
    final jadwalSub = dashboardData['jadwal_next_label'] == ''
        ? 'Belum ada jadwal'
        : dashboardData['jadwal_next_label'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: fetchDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== HEADER =====
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppShadows.button,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            widget.user['name']?[0] ?? 'U',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selamat Datang! 👋',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Halo, ${widget.user['name'] ?? 'Sahabat'}!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: const CircleBorder(),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          splashColor: Colors.white30,
                          onTap: () => _showComingSoon('Notifikasi'),
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ===== BANNER PREMIUM =====
                SizedBox(
                  height: 200,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: banners.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildBannerItem(banners[i]),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    banners.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _currentBanner == i ? 28 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _currentBanner == i
                            ? AppColors.primary
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ===== RINGKASAN REAL =====
                const Text(
                  'Ringkasan Kamu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                _loadingData
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                              color: AppColors.primary),
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              '${dashboardData['hewan_count']}',
                              'Hewan Diadopsi',
                              hewanSub,
                              Icons.pets,
                              AppColors.primary,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        MyPetsScreen(user: widget.user)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              '${dashboardData['jadwal_count']}',
                              'Jadwal Perawatan',
                              jadwalSub,
                              Icons.event,
                              AppColors.success,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        MyPetsScreen(user: widget.user)),
                              ),
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 24),

                // ===== JADWAL PERAWATAN REAL =====
                const Text(
                  '📅 Jadwal Perawatan Mendatang',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                upcoming.isEmpty
                    ? PawCard(
                        child: Column(
                          children: [
                            Icon(Icons.event_busy,
                                size: 44, color: AppColors.textLight),
                            const SizedBox(height: 10),
                            const Text(
                              'Belum ada jadwal perawatan',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textMedium,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Adopsi hewan atau booking perawatan untuk mulai',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textLight,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            HomeScreen(user: widget.user)),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.pets,
                                            color: AppColors.primary, size: 16),
                                        SizedBox(width: 6),
                                        Text(
                                          'Adopsi',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            BookingScreen(user: widget.user)),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.purple
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.event,
                                            color: AppColors.purple, size: 16),
                                        SizedBox(width: 6),
                                        Text(
                                          'Booking',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.purple,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: upcoming.map((c) => _careRow(c)).toList(),
                      ),
                const SizedBox(height: 24),

                // ===== LAYANAN UTAMA =====
                const Text(
                  'Layanan Utama',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: layanan.cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: layanan.ratio,
                  children: [
                    _serviceCard(
                      'Adopsi Hewan',
                      '25+ hewan tersedia',
                      Icons.pets,
                      AppColors.primary,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => HomeScreen(user: widget.user)),
                      ),
                    ),
                    _serviceCard(
                      'Hewan Saya',
                      'Kelola peliharaanmu',
                      Icons.favorite,
                      AppColors.success,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                MyPetsScreen(user: widget.user)),
                      ),
                    ),
                    _serviceCard(
                      'Booking Perawatan', // ✅ UBAH DARI "Booking Grooming"
                      'Vaksin, Grooming, dll',
                      Icons.event,
                      AppColors.purple,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                BookingScreen(user: widget.user)), // ✅ NAVIGASI KE BOOKING
                      ),
                    ),
                    _serviceCard(
                      'Konsultasi Dokter',
                      'Tanya dokter hewan',
                      Icons.medical_services,
                      AppColors.pink,
                      () => _showComingSoon('Konsultasi Dokter'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ===== LAPORAN & BANTUAN =====
                const Text(
                  'Laporan & Bantuan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _reportCard(
                        'Lapor Hewan Hilang',
                        'Bantu temukan hewan',
                        Icons.report_problem,
                        AppColors.danger,
                        () => _showComingSoon('Lapor Hewan Hilang'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _reportCard(
                        'Hewan Ditemukan',
                        'Laporkan hewan terlantar',
                        Icons.find_in_page,
                        AppColors.success,
                        () => _showComingSoon('Lapor Hewan Ditemukan'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== BANNER PREMIUM =====
  Widget _buildBannerItem(Map<String, dynamic> b) {
    return GestureDetector(
      onTap: () => _navigateBanner(b['target'] as String),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [b['c1'] as Color, b['c2'] as Color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: (b['c1'] as Color).withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: -40,
                bottom: -50,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              Positioned(
                right: 60,
                top: -30,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
              ),
              Positioned(
                right: -10,
                top: 50,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
              ),
              _pawPattern(),
              Positioned(
                right: 16,
                bottom: 8,
                child: Text(
                  b['emoji'] as String,
                  style: const TextStyle(fontSize: 72),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        b['badge'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      b['title'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      b['subtitle'] as String,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => _navigateBanner(b['target'] as String),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: (b['accent'] as Color)
                                  .withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              b['cta'] as String,
                              style: TextStyle(
                                color: b['accent'] as Color,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.arrow_forward_rounded,
                                size: 14, color: b['accent'] as Color),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pawPattern() {
    return Stack(
      children: [
        Positioned(
            right: 110, top: 20, child: _miniPaw(0.18, -20)),
        Positioned(
            right: 140, top: 60, child: _miniPaw(0.12, 15)),
        Positioned(
            right: 90, top: 70, child: _miniPaw(0.15, 30)),
        Positioned(
            left: 20, bottom: 90, child: _miniPaw(0.10, -10)),
      ],
    );
  }

  Widget _miniPaw(double opacity, double angle) {
    return Transform.rotate(
      angle: angle * 3.14159 / 180,
      child: Icon(
        Icons.pets,
        size: 16,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }

  // ===== WIDGET PENDUKUNG =====
  Widget _careRow(dynamic c) {
    final (icon, color) = _careMeta(c['care_type'] ?? '');
    final rel = _relativeDate(c['care_date'] ?? '');
    final urgent = rel == 'Hari ini' || rel == 'Besok';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PawCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MyPetsScreen(user: widget.user)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${c['care_type']} - ${c['pet_name']}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      if (urgent) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Urgent',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(rel,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMedium)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textMedium, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String v, String t, String s, IconData i, Color c,
      VoidCallback onTap) {
    return PawCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(i, color: c, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: c)),
                Text(t,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMedium)),
                Text(s,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 10,
                        color: c,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceCard(
      String t, String s, IconData i, Color c, VoidCallback onTap) {
    return PawCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(i, color: c, size: 24),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark)),
              const SizedBox(height: 4),
              Text(s,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textMedium)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reportCard(
      String t, String s, IconData i, Color c, VoidCallback onTap) {
    return PawCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(i, color: c, size: 22),
          ),
          const SizedBox(height: 12),
          Text(t,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text(s,
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textMedium)),
        ],
      ),
    );
  }
}