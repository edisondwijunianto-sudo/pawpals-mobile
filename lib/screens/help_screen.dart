import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/paw_card.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final List<Map<String, String>> faqs = [
    {'q': 'Bagaimana cara mengadopsi hewan?', 'a': 'Masuk ke tab Adopsi, pilih hewan favorit, lalu klik "Ajukan Adopsi". Isi form dan tunggu verifikasi dari shelter.'},
    {'q': 'Berapa lama proses adopsi?', 'a': 'Umumnya 1-7 hari kerja. Tim shelter akan menghubungi via WhatsApp untuk survei dan wawancara.'},
    {'q': 'Apakah ada biaya adopsi?', 'a': 'Tidak ada biaya beli hewan. Donasi sukarela untuk operasional shelter sangat appreciated.'},
    {'q': 'Bagaimana jika pengajuan ditolak?', 'a': 'Anda bisa mengajukan ulang dengan melengkapi syarat yang kurang. Tim kami akan beri feedback.'},
    {'q': 'Apakah hewan sudah divaksin?', 'a': 'Semua hewan di PawPals sudah melalui cek medis. Status vaksin tertera di detail masing-masing hewan.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Bantuan'), backgroundColor: AppColors.background, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Kontak
          PawCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📞 Hubungi Kami', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                const SizedBox(height: 12),
                _contactRow(Icons.phone, 'WhatsApp', '0812-3456-7890'),
                _contactRow(Icons.email, 'Email', 'support@pawpals.com'),
                _contactRow(Icons.location_on, 'Alamat', 'Jl. Kebon Jeruk Raya 123, Jakarta'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('❓ FAQ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          ...faqs.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PawCard(
              padding: const EdgeInsets.all(16),
              child: ExpansionTile(
                iconColor: AppColors.primary,
                collapsedIconColor: AppColors.textMedium,
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(top: 8),
                title: Text(f['q']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(f['a']!, style: const TextStyle(fontSize: 13, color: AppColors.textMedium, height: 1.5)),
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontSize: 13, color: AppColors.textMedium)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark))),
        ],
      ),
    );
  }
}