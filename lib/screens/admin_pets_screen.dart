import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';

class AdminPetsScreen extends StatefulWidget {
  const AdminPetsScreen({super.key});

  @override
  State<AdminPetsScreen> createState() => _AdminPetsScreenState();
}

class _AdminPetsScreenState extends State<AdminPetsScreen> {
  List<dynamic> pets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPets();
  }

  Future<void> fetchPets() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse('${getBaseUrl()}/get_admin_pets.php');
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        setState(() {
          pets = data['data'] ?? [];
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

  Future<void> deletePet(int petId, String petName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Hewan?'),
        content: Text('Yakin ingin menghapus "$petName"? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final url = Uri.parse('${getBaseUrl()}/delete_pet.php');
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'pet_id': petId}),
      );
      final data = jsonDecode(res.body);
      if (!mounted) return;
      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$petName berhasil dihapus'), backgroundColor: AppColors.success),
        );
        fetchPets();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Gagal hapus')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Tersedia': return AppColors.success;
      case 'Dalam Proses Adopsi': return AppColors.warning;
      case 'Sudah Diadopsi': return AppColors.textMedium;
      default: return AppColors.textMedium;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Manajemen Hewan', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: fetchPets,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fitur tambah hewan segera hadir!')),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : pets.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.pets_outlined, size: 64, color: AppColors.textLight),
                      const SizedBox(height: 12),
                      const Text('Belum ada hewan', style: TextStyle(color: AppColors.textMedium)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: pets.length,
                  itemBuilder: (context, index) {
                    final p = pets[index];
                    return _petCard(p);
                  },
                ),
    );
  }

  Widget _petCard(dynamic p) {
    final status = p['status'] ?? 'Tersedia';
    final statusColor = _statusColor(status);
    final speciesEmoji = {
      'Kucing': '🐱',
      'Anjing': '🐶',
      'Kelinci': '🐰',
      'Lainnya': '🐾',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PawCard(
        child: Row(
          children: [
            // Foto hewan
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                p['image_url'] ?? '',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 70,
                  height: 70,
                  color: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.pets, color: AppColors.primary, size: 32),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${speciesEmoji[p['species']] ?? '🐾'} ${p['name'] ?? 'Tanpa Nama'}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${p['breed'] ?? '-'} • ${p['age'] ?? '-'} • ${p['gender'] ?? '-'}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          p['species'] ?? '-',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.info),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Action buttons
            Column(
              children: [
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur edit hewan segera hadir!')),
                    );
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.edit, color: AppColors.primary, size: 18),
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => deletePet(p['id'], p['name']),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete, color: AppColors.danger, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}