import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';

class BookingDetailScreen extends StatelessWidget {
  final Map<String, dynamic> booking;
  final bool isAdmin;

  const BookingDetailScreen({
    super.key,
    required this.booking,
    this.isAdmin = false,
  });

  String _formatRupiah(int? amount) {
    if (amount == null) return 'Rp 0';
    return 'Rp ${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending': return AppColors.warning;
      case 'Confirmed': return AppColors.info;
      case 'In Progress': return AppColors.purple;
      case 'Completed': return AppColors.success;
      case 'Cancelled': return AppColors.danger;
      default: return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Pending': return Icons.hourglass_empty;
      case 'Confirmed': return Icons.check_circle_outline;
      case 'In Progress': return Icons.autorenew;
      case 'Completed': return Icons.task_alt;
      case 'Cancelled': return Icons.cancel;
      default: return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = (booking['status'] ?? 'Pending').toString();
    final paymentStatus = (booking['payment_status'] ?? 'Unpaid').toString();
    final statusColor = _statusColor(status);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Detail Booking',
            style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ===== HEADER STATUS =====
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [statusColor, statusColor.withValues(alpha: 0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(_statusIcon(status), color: Colors.white, size: 48),
                const SizedBox(height: 12),
                Text(
                  '${booking['service_type']} - ${booking['pet_name']}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ===== INFO BOOKING =====
          PawCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📋 Informasi Booking',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _infoRow('Layanan', booking['service_type'] ?? '-'),
                _infoRow('Hewan', booking['pet_name'] ?? '-'),
                _infoRow('Tanggal', _formatDate(booking['booking_date'])),
                _infoRow('Jam', booking['booking_time'] ?? '-'),
                if (booking['notes'] != null && booking['notes'].toString().isNotEmpty)
                  _infoRow('Catatan', booking['notes']),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ===== INFO USER (Admin only) =====
          if (isAdmin) ...[
            PawCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('👤 Informasi User',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _infoRow('Nama', booking['user_name'] ?? '-'),
                  _infoRow('Email', booking['user_email'] ?? '-'),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ===== PEMBAYARAN =====
          PawCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💳 Pembayaran',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Biaya',
                        style: TextStyle(color: AppColors.textMedium)),
                    Text(
                      _formatRupiah(booking['total_cost'] as int?),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Status Pembayaran',
                        style: TextStyle(color: AppColors.textMedium)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: (paymentStatus == 'Paid'
                                ? AppColors.success
                                : AppColors.danger)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        paymentStatus == 'Paid'
                            ? 'Lunas'
                            : (paymentStatus == 'DP' ? 'DP' : 'Belum Bayar'),
                        style: TextStyle(
                          color: paymentStatus == 'Paid'
                              ? AppColors.success
                              : AppColors.danger,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ===== PROGRESS TRACKER =====
          if (status != 'Cancelled')
            PawCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📊 Progress Status',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildTimeline(status),
                ],
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textMedium)),
          ),
          const Text(':', style: TextStyle(color: AppColors.textMedium)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark)),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(String currentStatus) {
    final steps = [
      {'status': 'Pending', 'label': 'Diajukan', 'icon': Icons.send},
      {'status': 'Confirmed', 'label': 'Dikonfirmasi', 'icon': Icons.check_circle},
      {'status': 'In Progress', 'label': 'Dikerjakan', 'icon': Icons.autorenew},
      {'status': 'Completed', 'label': 'Selesai', 'icon': Icons.task_alt},
    ];

    final currentIndex = steps.indexWhere((s) => s['status'] == currentStatus);

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final color = isCompleted || isCurrent ? AppColors.success : Colors.grey[400]!;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: isCurrent
                        ? Border.all(color: color, width: 2)
                        : null,
                  ),
                  child: Icon(
                    isCompleted ? Icons.check : step['icon'] as IconData,
                    color: color,
                    size: 18,
                  ),
                ),
                if (index < steps.length - 1)
                  Container(
                    width: 2,
                    height: 40,
                    color: isCompleted ? AppColors.success : Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step['label'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCompleted || isCurrent
                              ? AppColors.textDark
                              : Colors.grey[600],
                        )),
                    const SizedBox(height: 2),
                    Text(
                      isCompleted
                          ? 'Selesai'
                          : (isCurrent ? 'Sedang berlangsung' : 'Menunggu'),
                      style: TextStyle(
                          fontSize: 11,
                          color: isCompleted || isCurrent
                              ? AppColors.success
                              : Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}