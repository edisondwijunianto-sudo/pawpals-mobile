import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';
import 'booking_detail_screen.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  List<dynamic> bookings = [];
  bool isLoading = true;

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    setState(() => isLoading = true);
    try {
      final res = await http
          .get(Uri.parse('${getBaseUrl()}/get_admin_bookings.php'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        setState(() {
          bookings = data['data'] ?? [];
          isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint('Fetch error: $e');
    }
  }

  Future<void> updateStatus(int bookingId, String newStatus) async {
    try {
      final res = await http.post(
        Uri.parse('${getBaseUrl()}/update_booking.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'booking_id': bookingId, 'status': newStatus}),
      );

      if (!mounted) return;
      final decoded = jsonDecode(res.body);
      if (decoded['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status berhasil diubah menjadi $newStatus'),
            backgroundColor: AppColors.success,
          ),
        );
        fetchBookings();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${decoded['message'] ?? 'Unknown'}'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      debugPrint('Update error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _showStatusOptions(dynamic b) {
    final bookingId = _toInt(b['id']);
    final serviceType = (b['service_type'] ?? '-').toString();
    final petName = (b['pet_name'] ?? '-').toString();
    final userName = (b['user_name'] ?? '-').toString();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.85,
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: 24 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text('Ubah Status Booking',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text('$serviceType - $petName',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
              Text('User: $userName',
                  style: const TextStyle(
                      color: AppColors.textMedium, fontSize: 13)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingDetailScreen(
                          booking: Map<String, dynamic>.from(b),
                          isAdmin: true,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Lihat Detail'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.textDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _statusBtn(bookingId, 'Confirmed', AppColors.info),
              _statusBtn(bookingId, 'In Progress', AppColors.purple),
              _statusBtn(bookingId, 'Completed', AppColors.success),
              _statusBtn(bookingId, 'Cancelled', AppColors.danger),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBtn(int bookingId, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            updateStatus(bookingId, status);
            Navigator.pop(context);
          },
          child: Text('Jadikan $status',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Color _getColor(String status) {
    switch (status) {
      case 'Pending': return AppColors.warning;
      case 'Confirmed': return AppColors.info;
      case 'In Progress': return AppColors.purple;
      case 'Completed': return AppColors.success;
      case 'Cancelled': return AppColors.danger;
      default: return Colors.grey;
    }
  }

  String _paymentLabel(String p) {
    if (p == 'Paid') return 'Lunas';
    if (p == 'DP') return 'DP';
    return 'Belum Bayar';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Kelola Booking',
            style: TextStyle(
                color: AppColors.textDark, fontWeight: FontWeight.bold)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchBookings,
              child: bookings.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(20),
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada booking masuk.')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: bookings.length,
                      itemBuilder: (ctx, i) {
                        final b = bookings[i];
                        final status = (b['status'] ?? 'Pending').toString();
                        final payment =
                            (b['payment_status'] ?? 'Unpaid').toString();
                        final statusColor = _getColor(status);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: PawCard(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookingDetailScreen(
                                    booking: Map<String, dynamic>.from(b),
                                    isAdmin: true,
                                  ),
                                ),
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: statusColor
                                            .withValues(alpha: 0.12),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Icon(Icons.pets,
                                          color: statusColor, size: 24),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${b['service_type']} - ${b['pet_name']}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15),
                                          ),
                                          Text(
                                            '${b['user_name']} • ${b['booking_date']}',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textMedium),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor
                                            .withValues(alpha: 0.12),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Text(status,
                                          style: TextStyle(
                                              color: statusColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11)),
                                    ),
                                  ],
                                ),
                                const Divider(height: 20),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text('Pembayaran:',
                                            style: TextStyle(
                                                fontSize: 11,
                                                color:
                                                    AppColors.textMedium)),
                                        Text(
                                          _paymentLabel(payment),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: payment == 'Paid'
                                                ? AppColors.success
                                                : AppColors.danger,
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () => _showStatusOptions(b),
                                      icon: const Icon(Icons.edit, size: 16),
                                      label: const Text('Update Status'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}