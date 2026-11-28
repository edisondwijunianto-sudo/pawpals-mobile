import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';
import 'booking_detail_screen.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const BookingScreen({super.key, required this.user});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  List<dynamic> bookings = [];
  List<dynamic> userPets = [];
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
      final results = await Future.wait([
        http.get(Uri.parse('${getBaseUrl()}/get_bookings.php?user_id=$userId')),
        http.get(Uri.parse('${getBaseUrl()}/get_adoptions.php?user_id=$userId')),
        http.get(Uri.parse('${getBaseUrl()}/get_user_pets.php?user_id=$userId')),
      ]);

      if (!mounted) return;

      final bookingsData = jsonDecode(results[0].body);
      final bookingsList = bookingsData is Map ? (bookingsData['data'] ?? []) : bookingsData;

      final adoptionsData = jsonDecode(results[1].body);
      final adoptionsList = adoptionsData is Map ? (adoptionsData['data'] ?? []) : adoptionsData;
      final approvedAdoptions = adoptionsList
          .where((a) => a['status'] == 'Disetujui')
          .map((a) => {
                'pet_id': a['pet_id'] as int,
                'pet_name': (a['pet_name'] ?? 'Hewan Adopsi').toString(),
                'source': 'Adopsi',
              })
          .toList();

      final petsData = jsonDecode(results[2].body);
      final petsList = petsData is Map ? (petsData['data'] ?? []) : petsData;
      final personalPets = petsList
          .map((p) => {
                'pet_id': p['id'] as int,
                'pet_name': (p['name'] ?? 'Hewan Pribadi').toString(),
                'source': 'Pribadi',
              })
          .toList();

      if (!mounted) return;
      setState(() {
        bookings = bookingsList;
        userPets = [...approvedAdoptions, ...personalPets];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint('Error: $e');
    }
  }

  int _getStatusStep(String status) {
    switch (status) {
      case 'Pending': return 1;
      case 'Confirmed': return 2;
      case 'In Progress': return 3;
      case 'Completed': return 4;
      case 'Cancelled': return 0;
      default: return 0;
    }
  }

  String _getStatusMessage(String status, String paymentStatus) {
    if (status == 'Cancelled') return 'Booking dibatalkan';
    switch (status) {
      case 'Pending':
        return paymentStatus == 'Paid'
            ? 'Menunggu konfirmasi admin'
            : 'Silakan lakukan pembayaran untuk diproses';
      case 'Confirmed':
        return 'Booking dikonfirmasi, menunggu jadwal';
      case 'In Progress':
        return 'Layanan sedang berlangsung';
      case 'Completed':
        return 'Layanan selesai. Beri rating!';
      default:
        return '';
    }
  }

  void _showBookingForm() {
    int? selectedPetId = userPets.isNotEmpty ? userPets.first['pet_id'] as int : null;
    String selectedPetName = userPets.isNotEmpty ? userPets.first['pet_name'] as String : 'Hewan';
    String service = 'Grooming';
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 10, minute: 0);
    String notes = '';
    int cost = 150000;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('📅 Booking Layanan',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                if (userPets.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.warning),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Anda belum punya hewan. Adopsi hewan atau tambah hewan pribadi terlebih dahulu.',
                            style: TextStyle(fontSize: 12, color: AppColors.textDark),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    initialValue: selectedPetId,
                    decoration: const InputDecoration(labelText: 'Pilih Hewan *'),
                    items: userPets.map<DropdownMenuItem<int>>((p) {
                      return DropdownMenuItem<int>(
                        value: p['pet_id'] as int,
                        child: Text(
                          '${p['pet_name']} (${p['source']})',
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setModalState(() {
                        selectedPetId = v;
                        selectedPetName = userPets.firstWhere((p) => p['pet_id'] == v)['pet_name'];
                      });
                    },
                  ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: service,
                  decoration: const InputDecoration(labelText: 'Layanan'),
                  items: ['Grooming', 'Vaksin', 'Check-up', 'Steril']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setModalState(() {
                      service = v;
                      if (v == 'Grooming') {
                        cost = 150000;
                      } else if (v == 'Vaksin') {
                        cost = 200000;
                      } else if (v == 'Check-up') {
                        cost = 100000;
                      } else {
                        cost = 500000;
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal'),
                  subtitle: Text(
                      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (d != null) {
                      setModalState(() => selectedDate = d);
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Jam'),
                  subtitle: Text(selectedTime.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (t != null) {
                      setModalState(() => selectedTime = t);
                    }
                  },
                ),
                TextField(
                  decoration:
                      const InputDecoration(labelText: 'Catatan Keluhan (Opsional)'),
                  onChanged: (v) => notes = v,
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Estimasi Biaya:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        'Rp ${cost.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: userPets.isEmpty
                          ? Colors.grey
                          : AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: userPets.isEmpty
                        ? null
                        : () async {
                            if (selectedPetId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Pilih hewan terlebih dahulu!')),
                              );
                              return;
                            }
                            final res = await http.post(
                              Uri.parse('${getBaseUrl()}/create_booking.php'),
                              headers: {'Content-Type': 'application/json'},
                              body: jsonEncode({
                                'user_id': widget.user['id'],
                                'pet_id': selectedPetId,
                                'pet_name': selectedPetName,
                                'service_type': service,
                                'booking_date':
                                    '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                                'booking_time':
                                    '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00',
                                'total_cost': cost,
                                'notes': notes,
                              }),
                            );
                            if (!mounted) return;
                            if (jsonDecode(res.body)['success'] == true) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Booking Berhasil! Menunggu konfirmasi admin.'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                              fetchAllData();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Gagal: ${jsonDecode(res.body)['error'] ?? 'Unknown'}'),
                                  backgroundColor: AppColors.danger,
                                ),
                              );
                            }
                          },
                    child: Text(
                      userPets.isEmpty
                          ? 'Tidak Ada Hewan'
                          : 'Konfirmasi Booking',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPayment(dynamic booking) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('💳 Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Total: Rp ${booking['total_cost']}',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary)),
            const SizedBox(height: 20),
            const Text('Pilih Metode:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.qr_code),
              title: const Text('QRIS (Lunas)'),
              onTap: () async {
                if (!ctx.mounted) return;
                await _processPayment(booking['id'], 'Paid', ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Transfer Bank (DP)'),
              onTap: () async {
                if (!ctx.mounted) return;
                await _processPayment(booking['id'], 'DP', ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processPayment(int id, String status, BuildContext ctx) async {
    await http.post(
      Uri.parse('${getBaseUrl()}/update_booking.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'booking_id': id, 'payment_status': status}),
    );
    if (!ctx.mounted) return;
    Navigator.pop(ctx);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Pembayaran $status Berhasil!'),
      backgroundColor: AppColors.success,
    ));
    fetchAllData();
  }

  void _showRating(dynamic booking) {
    int rating = 5;
    String comment = '';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('⭐ Beri Rating'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    icon: Icon(i < rating ? Icons.star : Icons.star_border,
                        color: Colors.amber, size: 32),
                    onPressed: () => setS(() => rating = i + 1),
                  ),
                ),
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Komentar'),
                onChanged: (v) => comment = v,
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            TextButton(
              onPressed: () async {
                await http.post(
                  Uri.parse('${getBaseUrl()}/update_booking.php'),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({
                    'booking_id': booking['id'],
                    'user_id': widget.user['id'],
                    'rating': rating,
                    'comment': comment,
                  }),
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Terima kasih atas ratingnya!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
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

  Widget _buildProgressTracker(String status) {
    final currentStep = _getStatusStep(status);
    final steps = ['Pending', 'Confirmed', 'In Progress', 'Completed'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.textLight.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(4, (index) {
              final step = index + 1;
              final isCompleted = step <= currentStep;
              final isCurrent = step == currentStep;

              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isCompleted ? AppColors.success : Colors.grey[300],
                        shape: BoxShape.circle,
                        border: isCurrent ? Border.all(color: AppColors.success, width: 3) : null,
                      ),
                      child: Icon(
                        isCompleted ? Icons.check : Icons.circle,
                        color: isCompleted ? Colors.white : Colors.grey[400],
                        size: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      steps[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isCompleted ? AppColors.success : Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                height: 3,
                width: MediaQuery.of(context).size.width * 0.75 * (currentStep / 4),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Booking Perawatan',
            style: TextStyle(
                color: AppColors.textDark, fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _showBookingForm,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchAllData,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text('📋 Riwayat Booking Saya',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),
                  bookings.isEmpty
                      ? PawCard(
                          child: Column(
                            children: [
                              Icon(Icons.event_busy,
                                  size: 48, color: AppColors.textLight),
                              const SizedBox(height: 12),
                              const Text('Belum ada booking',
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textMedium)),
                              const SizedBox(height: 4),
                              const Text(
                                'Klik tombol + untuk membuat booking baru',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.textLight),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: bookings
                              .map((b) => _buildBookingCard(b))
                              .toList(),
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildBookingCard(dynamic b) {
    final status = b['status'] ?? 'Pending';
    final paymentStatus = b['payment_status'] ?? 'Unpaid';
    final statusColor = _statusColor(status);
    final statusMessage = _getStatusMessage(status, paymentStatus);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PawCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookingDetailScreen(
                booking: Map<String, dynamic>.from(b),
                isAdmin: false,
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
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.pets, color: statusColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${b['service_type']} - ${b['pet_name']}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        '${b['booking_date']} • ${b['booking_time']}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMedium),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (status != 'Cancelled') ...[
              _buildProgressTracker(status),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(color: statusColor, width: 4),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    status == 'Cancelled' ? Icons.cancel : Icons.info_outline,
                    color: statusColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      statusMessage,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pembayaran:',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMedium)),
                    Text(
                      paymentStatus == 'Paid'
                          ? 'Lunas'
                          : (paymentStatus == 'DP' ? 'DP' : 'Belum Bayar'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: paymentStatus == 'Paid'
                            ? AppColors.success
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    if (status == 'Completed' && paymentStatus == 'Paid')
                      TextButton.icon(
                        onPressed: () => _showRating(b),
                        icon: const Icon(Icons.star, color: Colors.amber),
                        label: const Text('Beri Rating'),
                      ),
                    if (paymentStatus != 'Paid' && status != 'Cancelled')
                      ElevatedButton(
                        onPressed: () => _showPayment(b),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Bayar',
                            style: TextStyle(color: Colors.white)),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}