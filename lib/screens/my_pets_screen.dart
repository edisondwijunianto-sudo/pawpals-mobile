import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';

class MyPetsScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const MyPetsScreen({super.key, required this.user});

  @override
  State<MyPetsScreen> createState() => _MyPetsScreenState();
}

class _MyPetsScreenState extends State<MyPetsScreen> {
  List<dynamic> myAdoptions = [];
  List<dynamic> careSchedules = [];
  List<dynamic> dailyChecklists = [];
  List<dynamic> careTips = [];
  List<String> hewanNames = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  Future<void> fetchAllData() async {
    setState(() => isLoading = true);
    try {
      final userId = widget.user['id'];
      final today = DateTime.now().toIso8601String().split('T')[0];

      // Fetch adoptions, care schedules, care tips
      final results = await Future.wait([
        http.get(Uri.parse('${getBaseUrl()}/get_adoptions.php?user_id=$userId')),
        http.get(Uri.parse('${getBaseUrl()}/get_care_schedules.php?user_id=$userId')),
        http.get(Uri.parse('${getBaseUrl()}/get_care_tips.php')),
      ]);

      if (!mounted) return;

      final adoptionsData = jsonDecode(results[0].body)['data'] ?? [];
      final careSchedulesData = jsonDecode(results[1].body)['data'] ?? [];
      final careTipsData = jsonDecode(results[2].body)['data'] ?? [];

      // Ambil nama hewan dari adopsi yang disetujui
      final approvedAdoptions = adoptionsData
          .where((a) => a['status'] == 'Disetujui')
          .toList();
      
      hewanNames = approvedAdoptions
          .map((a) => a['pet_name'] ?? 'Hewan')
          .toList();

      // Ambil pet_id dari adopsi yang disetujui
      final approvedPetIds = approvedAdoptions
          .map((a) => a['pet_id'])
          .whereType<int>()
          .toList();

      // Fetch checklist untuk semua hewan yang disetujui
      List<dynamic> allChecklists = [];
      if (approvedPetIds.isNotEmpty) {
        for (var petId in approvedPetIds) {
          final checklistRes = await http.get(
            Uri.parse('${getBaseUrl()}/get_daily_checklists.php?user_id=$userId&pet_id=$petId&date=$today'),
          );
          if (checklistRes.statusCode == 200) {
            final checklistData = jsonDecode(checklistRes.body)['data'] ?? [];
            allChecklists.addAll(checklistData);
          }
        }
      }

      setState(() {
        myAdoptions = adoptionsData;
        careSchedules = careSchedulesData;
        dailyChecklists = allChecklists;
        careTips = careTipsData;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint('Error: $e');
    }
  }

  Future<void> toggleChecklist(int checklistId, bool isDone) async {
    try {
      final url = Uri.parse('${getBaseUrl()}/update_checklist.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'checklist_id': checklistId,
          'is_done': isDone ? 1 : 0,
        }),
      );

      if (!mounted) return;
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        // Refresh checklist
        await fetchAllData();
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending': return AppColors.warning;
      case 'Diproses': return AppColors.info;
      case 'Disetujui': return AppColors.success;
      case 'Ditolak': return AppColors.danger;
      default: return AppColors.textMedium;
    }
  }

  IconData _adoptionIcon(String status) {
    switch (status) {
      case 'Pending': return Icons.hourglass_empty;
      case 'Diproses': return Icons.hourglass_bottom;
      case 'Disetujui': return Icons.check_circle;
      case 'Ditolak': return Icons.cancel;
      default: return Icons.info;
    }
  }

  String _adoptionMessage(String status) {
    switch (status) {
      case 'Pending': return 'Pengajuan sedang menunggu review admin';
      case 'Diproses': return 'Admin sedang memverifikasi data Anda';
      case 'Disetujui': return 'Selamat! Silakan hubungi shelter untuk serah terima';
      case 'Ditolak': return 'Mohon maaf, pengajuan tidak disetujui';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Hewan Saya & Perawatan', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: fetchAllData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF48BB78), Color(0xFF68D391)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.favorite, color: Colors.white, size: 32),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hewan Peliharaan', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                                SizedBox(height: 4),
                                Text('Pantau kesehatan & jadwal perawatan', style: TextStyle(color: Colors.white70, fontSize: 13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ===== PENGAJUAN ADOPSI =====
                    const Text('📋 Pengajuan Adopsi Saya', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    myAdoptions.isEmpty
                        ? PawCard(
                            child: Column(
                              children: [
                                Icon(Icons.inbox_outlined, size: 48, color: AppColors.textLight),
                                const SizedBox(height: 12),
                                const Text('Belum ada pengajuan', style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
                              ],
                            ),
                          )
                        : Column(
                            children: myAdoptions.map((a) => _buildAdoptionCard(a)).toList(),
                          ),
                    const SizedBox(height: 24),

                    // ===== JADWAL PERAWATAN =====
                    const Text('📅 Jadwal Perawatan Mendatang', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    careSchedules.isEmpty
                        ? PawCard(
                            child: Column(
                              children: [
                                Icon(Icons.event_busy, size: 48, color: AppColors.textLight),
                                const SizedBox(height: 12),
                                const Text('Belum ada jadwal perawatan', style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
                              ],
                            ),
                          )
                        : Column(
                            children: careSchedules.map((s) => _buildCareScheduleCard(s)).toList(),
                          ),
                    const SizedBox(height: 24),

                    // ===== CHECKLIST HARIAN (DINAMIS) =====
                    Text(
                      '✅ Checklist Harian ${hewanNames.isEmpty ? 'Hewan' : hewanNames.first}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 12),
                    dailyChecklists.isEmpty
                        ? PawCard(
                            child: Column(
                              children: [
                                Icon(Icons.check_box_outline_blank, size: 48, color: AppColors.textLight),
                                const SizedBox(height: 12),
                                const Text('Belum ada checklist hari ini', style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
                              ],
                            ),
                          )
                        : PawCard(
                            child: Column(
                              children: dailyChecklists.map((c) => _buildChecklistItem(c)).toList(),
                            ),
                          ),
                    const SizedBox(height: 24),

                    // ===== TIPS PERAWATAN =====
                    const Text('💡 Tips Perawatan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    careTips.isEmpty
                        ? PawCard(
                            child: Column(
                              children: [
                                Icon(Icons.lightbulb_outline, size: 48, color: AppColors.textLight),
                                const SizedBox(height: 12),
                                const Text('Belum ada tips', style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
                              ],
                            ),
                          )
                        : Column(
                            children: careTips.map((t) => _buildTipCard(t)).toList(),
                          ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildAdoptionCard(dynamic a) {
    final status = a['status'] ?? 'Pending';
    final statusColor = _statusColor(status);

    return PawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(_adoptionIcon(status), color: statusColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a['pet_name'] ?? 'Hewan', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    Text(a['breed'] ?? '-', style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: statusColor, width: 3)),
            ),
            child: Row(
              children: [
                Icon(_adoptionIcon(status), color: statusColor, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(_adoptionMessage(status), style: TextStyle(fontSize: 12, color: AppColors.textDark, height: 1.4))),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text('Diajukan: ${a['created_at'] ?? '-'}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        ],
      ),
    );
  }

  Widget _buildCareScheduleCard(dynamic s) {
    final status = s['status'] ?? 'upcoming';
    final isCompleted = status == 'completed';
    final isMissed = status == 'missed';
    
    Color statusColor;
    IconData statusIcon;
    if (isCompleted) {
      statusColor = AppColors.success;
      statusIcon = Icons.check_circle;
    } else if (isMissed) {
      statusColor = AppColors.danger;
      statusIcon = Icons.cancel;
    } else {
      statusColor = AppColors.primary;
      statusIcon = Icons.event;
    }

    final careDate = s['care_date'] ?? '';
    final careType = s['care_type'] ?? '';
    final petName = s['pet_name'] ?? '';

    return PawCard(
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(statusIcon, color: statusColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('$careType - $petName', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                    if (isCompleted) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                        child: const Text('Selesai', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.success)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(careDate, style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                if (s['notes'] != null && s['notes'].toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(s['notes'], style: const TextStyle(fontSize: 11, color: AppColors.textLight), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(dynamic c) {
    final isDone = c['is_done'] == 1;
    final taskName = c['task_name'] ?? '';
    final taskTime = c['task_time'] ?? '';

    return InkWell(
      onTap: () => toggleChecklist(c['id'], !isDone),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              isDone ? Icons.check_circle : Icons.circle_outlined,
              color: isDone ? AppColors.success : AppColors.textLight,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    taskName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDone ? AppColors.textLight : AppColors.textDark,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(taskTime, style: const TextStyle(fontSize: 11, color: AppColors.textMedium)),
                ],
              ),
            ),
            if (isDone) const Text('Done ✓', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success)),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard(dynamic t) {
    final category = t['category'] ?? 'Umum';
    final title = t['title'] ?? '';
    final description = t['description'] ?? '';

    return PawCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
            child: Text(category, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.warning)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 12, color: AppColors.textMedium, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}