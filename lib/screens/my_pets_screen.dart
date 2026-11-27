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
  List<dynamic> userPets = [];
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

      // Fetch semua data
      final results = await Future.wait([
        http.get(Uri.parse('${getBaseUrl()}/get_adoptions.php?user_id=$userId')),
        http.get(Uri.parse('${getBaseUrl()}/get_user_pets.php?user_id=$userId')),
        http.get(Uri.parse('${getBaseUrl()}/get_care_schedules.php?user_id=$userId')),
        http.get(Uri.parse('${getBaseUrl()}/get_care_tips.php')),
      ]);

      if (!mounted) return;

      final adoptionsDecoded = jsonDecode(results[0].body);
      final adoptionsData = adoptionsDecoded is Map ? (adoptionsDecoded['data'] ?? []) : adoptionsDecoded;

      final userPetsDecoded = jsonDecode(results[1].body);
      final userPetsData = userPetsDecoded is Map ? (userPetsDecoded['data'] ?? []) : userPetsDecoded;

      final schedulesDecoded = jsonDecode(results[2].body);
      final careSchedulesData = schedulesDecoded is Map ? (schedulesDecoded['data'] ?? []) : schedulesDecoded;

      final tipsDecoded = jsonDecode(results[3].body);
      final careTipsData = tipsDecoded is Map ? (tipsDecoded['data'] ?? []) : tipsDecoded;

      // Gabungkan nama hewan dari adopsi + hewan pribadi
      final approvedAdoptions = adoptionsData.where((a) => a['status'] == 'Disetujui').toList();
      
      hewanNames = [
        ...approvedAdoptions.map((a) => (a['pet_name'] ?? 'Hewan').toString()),
        ...userPetsData.map((p) => (p['name'] ?? 'Hewan').toString()),
      ];

      // Fetch checklist untuk semua hewan (adopsi + pribadi)
      List<dynamic> allChecklists = [];
      
      // Checklist dari adopsi
      for (var a in approvedAdoptions) {
        final petId = a['pet_id'];
        final checklistRes = await http.get(
          Uri.parse('${getBaseUrl()}/get_daily_checklists.php?user_id=$userId&pet_id=$petId&date=$today'),
        );
        if (checklistRes.statusCode == 200) {
          final checklistDecoded = jsonDecode(checklistRes.body);
          final checklistData = checklistDecoded is Map ? (checklistDecoded['data'] ?? []) : checklistDecoded;
          allChecklists.addAll(checklistData);
        }
      }

      // Checklist dari hewan pribadi (jika ada)
      for (var p in userPetsData) {
        final petId = p['id'];
        final checklistRes = await http.get(
          Uri.parse('${getBaseUrl()}/get_daily_checklists.php?user_id=$userId&pet_id=$petId&date=$today'),
        );
        if (checklistRes.statusCode == 200) {
          final checklistDecoded = jsonDecode(checklistRes.body);
          final checklistData = checklistDecoded is Map ? (checklistDecoded['data'] ?? []) : checklistDecoded;
          allChecklists.addAll(checklistData);
        }
      }

      setState(() {
        myAdoptions = adoptionsData;
        userPets = userPetsData;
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
        body: jsonEncode({'checklist_id': checklistId, 'is_done': isDone ? 1 : 0}),
      );

      if (!mounted) return;
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        await fetchAllData();
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void _showAddPetDialog() {
    final nameController = TextEditingController();
    final speciesController = TextEditingController();
    final breedController = TextEditingController();
    final ageController = TextEditingController();
    final genderController = TextEditingController();
    final weightController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Hewan Pribadi'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama Hewan *')),
              TextField(controller: speciesController, decoration: const InputDecoration(labelText: 'Spesies * (Kucing/Anjing/dll)')),
              TextField(controller: breedController, decoration: const InputDecoration(labelText: 'Breed/Ras')),
              TextField(controller: ageController, decoration: const InputDecoration(labelText: 'Umur')),
              TextField(controller: genderController, decoration: const InputDecoration(labelText: 'Gender')),
              TextField(controller: weightController, decoration: const InputDecoration(labelText: 'Berat')),
              TextField(controller: notesController, decoration: const InputDecoration(labelText: 'Catatan'), maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              if (nameController.text.isEmpty || speciesController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama dan Spesies wajib diisi!')));
                return;
              }

              final url = Uri.parse('${getBaseUrl()}/add_user_pet.php');
              final response = await http.post(
                url,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({
                  'user_id': widget.user['id'],
                  'name': nameController.text,
                  'species': speciesController.text,
                  'breed': breedController.text,
                  'age': ageController.text,
                  'gender': genderController.text,
                  'weight': weightController.text,
                  'notes': notesController.text,
                }),
              );

              if (!mounted) return;
              Navigator.pop(ctx);

              final data = jsonDecode(response.body);
              if (data['success'] == true) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${nameController.text} berhasil ditambahkan!'), backgroundColor: AppColors.success));
                await fetchAllData();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Gagal')));
              }
            },
            child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> deleteUserPet(int petId, String petName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Hewan?'),
        content: Text('Yakin ingin menghapus "$petName" dari daftar perawatan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final url = Uri.parse('${getBaseUrl()}/delete_user_pet.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'pet_id': petId, 'user_id': widget.user['id']}),
      );

      if (!mounted) return;
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$petName berhasil dihapus'), backgroundColor: AppColors.success));
        await fetchAllData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Gagal')));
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _showAddPetDialog,
        child: const Icon(Icons.add, color: Colors.white),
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
                    const Text('📋 Pengajuan Adopsi PawPals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    myAdoptions.isEmpty
                        ? PawCard(
                            child: Column(
                              children: [
                                Icon(Icons.inbox_outlined, size: 48, color: AppColors.textLight),
                                const SizedBox(height: 12),
                                const Text('Belum ada pengajuan adopsi', style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
                              ],
                            ),
                          )
                        : Column(
                            children: myAdoptions.map((a) => _buildAdoptionCard(a)).toList(),
                          ),
                    const SizedBox(height: 24),

                    // ===== HEWAN PRIBADI =====
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('🐾 Hewan Pribadi Saya', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                        TextButton.icon(
                          onPressed: _showAddPetDialog,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Tambah'),
                          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    userPets.isEmpty
                        ? PawCard(
                            child: Column(
                              children: [
                                Icon(Icons.pets_outlined, size: 48, color: AppColors.textLight),
                                const SizedBox(height: 12),
                                const Text('Belum ada hewan pribadi', style: TextStyle(fontSize: 14, color: AppColors.textMedium)),
                                const SizedBox(height: 8),
                                const Text('Tambahkan hewan peliharaanmu untuk monitoring perawatan', style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                              ],
                            ),
                          )
                        : Column(
                            children: userPets.map((p) => _buildUserPetCard(p)).toList(),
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

                    // ===== CHECKLIST HARIAN =====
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

  Widget _buildUserPetCard(dynamic p) {
    return PawCard(
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.pets, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p['name'] ?? 'Hewan', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                Text('${p['species'] ?? '-'} • ${p['breed'] ?? '-'}', style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                if (p['age'] != null && p['age'].toString().isNotEmpty)
                  Text('${p['age']} • ${p['gender'] ?? ''} • ${p['weight'] ?? ''}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
              ],
            ),
          ),
          InkWell(
            onTap: () => deleteUserPet(p['id'], p['name']),
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete, color: AppColors.danger, size: 18),
            ),
          ),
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
    final petName = c['pet_name'] ?? '';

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
                  Text('$petName • $taskTime', style: const TextStyle(fontSize: 11, color: AppColors.textMedium)),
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