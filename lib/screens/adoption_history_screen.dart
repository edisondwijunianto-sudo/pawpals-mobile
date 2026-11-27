import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';

class AdoptionHistoryScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final String filter; // 'all' atau 'done'
  const AdoptionHistoryScreen({super.key, required this.user, this.filter = 'all'});

  @override
  State<AdoptionHistoryScreen> createState() => _AdoptionHistoryScreenState();
}

class _AdoptionHistoryScreenState extends State<AdoptionHistoryScreen> {
  List<dynamic> adoptions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse('${getBaseUrl()}/get_adoptions.php?user_id=${widget.user['id']}');
      final res = await http.get(url);
      final data = jsonDecode(res.body);
      if (!mounted) return;
      setState(() {
        adoptions = data['data'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Color _color(String s) => switch (s) {
    'Pending' => AppColors.warning, 'Diproses' => AppColors.info,
    'Disetujui' => AppColors.success, 'Ditolak' => AppColors.danger, _ => AppColors.textMedium,
  };

  @override
  Widget build(BuildContext context) {
    final list = widget.filter == 'done'
        ? adoptions.where((a) => a['status'] == 'Disetujui' || a['status'] == 'Ditolak').toList()
        : adoptions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.filter == 'done' ? 'Riwayat Adopsi' : 'Pengajuan Adopsi'),
        backgroundColor: AppColors.background, elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : list.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_outlined, size: 64, color: AppColors.textLight),
                      const SizedBox(height: 12),
                      Text(widget.filter == 'done' ? 'Belum ada riwayat' : 'Belum ada pengajuan', style: const TextStyle(color: AppColors.textMedium)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: list.length,
                  itemBuilder: (c, i) {
                    final a = list[i];
                    final s = a['status'] ?? 'Pending';
                    final col = _color(s);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PawCard(
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(a['image_url'] ?? '', width: 60, height: 60, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(width: 60, height: 60, color: AppColors.primary.withValues(alpha: 0.1), child: const Icon(Icons.pets, color: AppColors.primary))),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a['pet_name'] ?? '-', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                                  Text(a['breed'] ?? '-', style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                                  const SizedBox(height: 4),
                                  Text(a['created_at'] ?? '', style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: col.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                              child: Text(s, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: col)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}