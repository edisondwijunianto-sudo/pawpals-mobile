import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_button.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';

class AdminAdoptionsScreen extends StatefulWidget {
  const AdminAdoptionsScreen({super.key});

  @override
  State<AdminAdoptionsScreen> createState() => _AdminAdoptionsScreenState();
}

class _AdminAdoptionsScreenState extends State<AdminAdoptionsScreen> {
  List<dynamic> adoptions = [];
  bool isLoading = true;
  String filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    fetchAdoptions();
  }

  Future<void> fetchAdoptions({String status = ''}) async {
    setState(() => isLoading = true);
    try {
      var url = Uri.parse('${getBaseUrl()}/get_adoptions.php');
      if (status.isNotEmpty && status != 'Semua') {
        url = url.replace(queryParameters: {'status': status});
      }
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (!mounted) return;
        setState(() {
          adoptions = data['data'] ?? [];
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

  Future<void> updateStatus(int adoptionId, String newStatus) async {
    try {
      final url = Uri.parse('${getBaseUrl()}/update_adoption_status.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'adoption_id': adoptionId,
          'status': newStatus,
        }),
      );

      if (!mounted) return;
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status berhasil diubah menjadi $newStatus'),
            backgroundColor: AppColors.success,
          ),
        );
        fetchAdoptions(status: filterStatus == 'Semua' ? '' : filterStatus);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Gagal update status')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Pengajuan Adopsi', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Filter tabs
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _filterChip('Semua'),
                const SizedBox(width: 8),
                _filterChip('Pending'),
                const SizedBox(width: 8),
                _filterChip('Diproses'),
                const SizedBox(width: 8),
                _filterChip('Disetujui'),
                const SizedBox(width: 8),
                _filterChip('Ditolak'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : adoptions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined, size: 64, color: AppColors.textLight),
                            const SizedBox(height: 16),
                            Text('Belum ada pengajuan', style: TextStyle(fontSize: 16, color: AppColors.textMedium)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => fetchAdoptions(status: filterStatus == 'Semua' ? '' : filterStatus),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: adoptions.length,
                          itemBuilder: (context, index) {
                            final a = adoptions[index];
                            return _buildAdoptionCard(a);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String status) {
    final selected = filterStatus == status;
    return GestureDetector(
      onTap: () {
        setState(() => filterStatus = status);
        fetchAdoptions(status: status == 'Semua' ? '' : status);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : const Color(0xFFE5E7EB)),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  Widget _buildAdoptionCard(dynamic a) {
    final status = a['status'] ?? 'Pending';
    final statusColor = _statusColor(status);
    final canAction = status == 'Pending' || status == 'Diproses';

    return PawCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Nama + Status
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a['full_name'] ?? 'Tanpa Nama',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      'User ID: ${a['user_id']} • ${a['created_at'] ?? ''}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Info Hewan
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.pets, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hewan: ${a['pet_name'] ?? 'ID ' + (a['pet_id']?.toString() ?? '?')} (${a['breed'] ?? '-'})',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Detail Pengaju
          _infoRow(Icons.location_on, 'Alamat', a['address'] ?? '-'),
          const SizedBox(height: 6),
          if (a['occupation'] != null && a['occupation'].toString().isNotEmpty)
            _infoRow(Icons.work, 'Pekerjaan', a['occupation']),
          const SizedBox(height: 6),
          if (a['experience'] != null && a['experience'].toString().isNotEmpty)
            _infoRow(Icons.pets, 'Pengalaman', a['experience']),
          const SizedBox(height: 12),

          // Alasan
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: AppColors.warning, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💬 Alasan Mengadopsi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 4),
                Text(a['reason'] ?? '-', style: const TextStyle(fontSize: 13, color: AppColors.textMedium, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Action Buttons
          if (canAction)
            Row(
              children: [
                if (status == 'Pending')
                  Expanded(
                    child: PawButton(
                      label: 'Proses',
                      icon: Icons.play_arrow,
                      type: PawButtonType.outlined,
                      height: 42,
                      fontSize: 13,
                      onPressed: () => updateStatus(a['id'], 'Diproses'),
                    ),
                  ),
                if (status == 'Pending') const SizedBox(width: 8),
                Expanded(
                  child: PawButton(
                    label: 'Setujui',
                    icon: Icons.check,
                    type: PawButtonType.success,
                    height: 42,
                    fontSize: 13,
                    onPressed: () => _confirmUpdate(a['id'], 'Disetujui'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PawButton(
                    label: 'Tolak',
                    icon: Icons.close,
                    type: PawButtonType.danger,
                    height: 42,
                    fontSize: 13,
                    onPressed: () => _confirmUpdate(a['id'], 'Ditolak'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textMedium),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
        Expanded(
          child: Text(value, style: const TextStyle(fontSize: 12, color: AppColors.textDark, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }

  void _confirmUpdate(int id, String newStatus) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Konfirmasi $newStatus'),
        content: Text('Yakin ingin mengubah status pengajuan ini menjadi "$newStatus"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          PawButton(
            label: newStatus,
            type: newStatus == 'Disetujui' ? PawButtonType.success : PawButtonType.danger,
            height: 40,
            fontSize: 13,
            onPressed: () {
              Navigator.pop(ctx);
              updateStatus(id, newStatus);
            },
          ),
        ],
      ),
    );
  }
}