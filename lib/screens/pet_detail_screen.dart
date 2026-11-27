import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_button.dart';
import '../widgets/paw_card.dart';
import '../widgets/paw_progress.dart';
import '../utils/api_helper.dart';

class PetDetailScreen extends StatelessWidget {
  final dynamic pet;
  final Map<String, dynamic> user;

  const PetDetailScreen({super.key, required this.pet, required this.user});

  @override
  Widget build(BuildContext context) {
    final name = pet['name'] ?? 'Mochi';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: PawIconButton(
                icon: Icons.arrow_back,
                background: Colors.white,
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: PawIconButton(
                  icon: Icons.favorite_border,
                  background: Colors.white,
                  color: AppColors.primary,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$name ditambahkan ke favorit ❤️')),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    pet['image_url'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFE7EEFF),
                      child: const Icon(Icons.pets, size: 100, color: AppColors.primary),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          AppColors.textDark.withValues(alpha: 0.55),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 70,
                    left: 16,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        _photoBadge('Siap Diadopsi 💕', AppColors.primary),
                        _photoBadge('Lolos Cek Medis', AppColors.success),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Lihat Foto Lainnya',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                          SizedBox(width: 6),
                          Text('📸', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$name 🐱',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.favorite, size: 14, color: AppColors.success),
                            SizedBox(width: 4),
                            Text('Favorit 142x',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      PawChip(label: pet['breed'] ?? 'British Shorthair Mix', color: AppColors.warning),
                      PawChip(label: '#RES-2024-082', color: AppColors.info),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(child: _infoCircle('USIA', pet['age'] ?? '4 Bulan', 'Kitten Ceria', AppColors.primary)),
                      const SizedBox(width: 10),
                      Expanded(child: _infoCircle('GENDER', pet['gender'] ?? 'Jantan', 'Ramah', AppColors.info)),
                      const SizedBox(width: 10),
                      Expanded(child: _infoCircle('BOBOT', pet['weight'] ?? '2.1 kg', 'Ideal', AppColors.success)),
                    ],
                  ),
                  const SizedBox(height: 28),

                  const SectionTitle(title: '✨ Karakter & Sifat Gemas'),
                  PawCard(
                    child: const Column(
                      children: [
                        TraitBar(label: 'Tingkat Manja & Peluk', emoji: '🥰', value: 0.95, color: AppColors.primary, showStars: true),
                        TraitBar(label: 'Ramah Anak & Anabul Lain', emoji: '👨‍👩‍👧', value: 0.90, color: AppColors.success),
                        TraitBar(label: 'Tingkat Energi Aktif', emoji: '⚡', value: 0.65, color: AppColors.warning),
                        TraitBar(label: 'Kerapian Litter Box', emoji: '🚽', value: 1.0, color: AppColors.success),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const SectionTitle(title: '🩺 Status Medis & Kesehatan'),
                  PawCard(
                    child: const Column(
                      children: [
                        MedicalItem(title: 'Vaksinasi Feline 3 & 4', subtitle: 'Lengkap 2 dosis pertama', badge: 'Selesai', badgeColor: AppColors.success),
                        SizedBox(height: 10),
                        MedicalItem(title: 'Sterilisasi / Kastrasi', subtitle: 'Pulih sempurna & luka bersih', badge: 'Steril', badgeColor: AppColors.purple),
                        SizedBox(height: 10),
                        MedicalItem(title: 'Bebas Kutu, Jamur & Cacing', subtitle: 'Obat rutin tiap bulan', badge: 'Terverifikasi', badgeColor: AppColors.info),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  StoryBlock(
                    title: 'Kisah & Latar Belakang $name',
                    story: '$name diselamatkan saat hujan deras di teras toko kelontong di Jakarta Selatan. Tubuhnya dulu mengigil, namun kini tumbuh menjadi anak bulu yang periang, sehat, dan penuh kasih!',
                    quote: 'Sangat suka mendengkur keras saat diusap, paling hobi mengejar bola wol ungu, dan selalu menunggu di dekat pintu saat kamu pulang kerja.',
                  ),
                  const SizedBox(height: 24),

                  const SopCard(
                    steps: [
                      SopStep('Formulir Online & Verifikasi Rumah', 'Isi komitmen rawat & kesiapan ruangan.', AppColors.primary),
                      SopStep('Survei & Temu Interaksi di Shelter', 'Kunjungan untuk perkenalan dengan hewan.', AppColors.warning),
                      SopStep('Serah Terima & Pendampingan', 'Buku vaksin diserahkan, update berkala.', AppColors.success),
                    ],
                  ),
                  const SizedBox(height: 24),

                  PawCard(
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const Icon(Icons.person, color: AppColors.primary, size: 26),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tim Pengasuh Shelter PawPals',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                              SizedBox(height: 2),
                              Text('drh. Intan & Budi • Caretaker',
                                  style: TextStyle(fontSize: 12, color: AppColors.textMedium)),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.circle, size: 8, color: AppColors.success),
                                  SizedBox(width: 4),
                                  Text('Jaga Hari Ini: 08.00 - 17.00 WIB',
                                      style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 110),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.textDark.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                PawIconButton(
                  icon: Icons.favorite,
                  background: AppColors.primary.withValues(alpha: 0.1),
                  color: AppColors.primary,
                  size: 52,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$name favorit! ❤️')),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PawButton(
                    label: 'Ajukan Adopsi ke Shelter',
                    icon: Icons.pets,
                    height: 52,
                    fontSize: 15,
                    onPressed: () => _showAdoptionDialog(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _infoCircle(String label, String value, String sub, Color color) {
    return PawCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textLight, letterSpacing: 1)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text(sub, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _showAdoptionDialog(BuildContext context) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final occupationController = TextEditingController();
    final experienceController = TextEditingController();
    final reasonController = TextEditingController();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Ajukan Adopsi',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    PawIconButton(
                      icon: Icons.close,
                      size: 36,
                      background: AppColors.textDark.withValues(alpha: 0.05),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Lengkapi data berikut. Tim kami akan menghubungi Anda dalam 1x24 jam.',
                  style: TextStyle(fontSize: 13, color: AppColors.textMedium, height: 1.5),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap *',
                    prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Alamat Lengkap *',
                    prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: occupationController,
                  decoration: InputDecoration(
                    labelText: 'Pekerjaan',
                    prefixIcon: const Icon(Icons.work_outline, color: AppColors.primary),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: experienceController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Pengalaman Merawat Hewan',
                    prefixIcon: const Icon(Icons.pets, color: AppColors.primary),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Alasan Mengadopsi *',
                    prefixIcon: const Icon(Icons.edit_note, color: AppColors.primary),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: isSubmitting
                      ? const Center(child: CircularProgressIndicator())
                      : PawButton(
                          label: 'Kirim Pengajuan',
                          icon: Icons.send,
                          onPressed: () async {
                            if (nameController.text.isEmpty ||
                                addressController.text.isEmpty ||
                                reasonController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Field bertanda * wajib diisi!')),
                              );
                              return;
                            }

                            setModalState(() => isSubmitting = true);

                            try {
                              final url = Uri.parse('${getBaseUrl()}/submit_adoption.php');
                              final response = await http.post(
                                url,
                                headers: {'Content-Type': 'application/json'},
                                body: jsonEncode({
                                  'user_id': user['id'],
                                  'pet_id': pet['id'],
                                  'full_name': nameController.text,
                                  'address': addressController.text,
                                  'occupation': occupationController.text,
                                  'experience': experienceController.text,
                                  'reason': reasonController.text,
                                }),
                              );

                              if (!context.mounted) return;
                              setModalState(() => isSubmitting = false);

                              final data = jsonDecode(response.body);
                              if (data['success'] == true) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Pengajuan adopsi ${pet['name']} terkirim! 🎉'),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(data['message'] ?? 'Gagal mengirim pengajuan')),
                                );
                              }
                            } catch (e) {
                              if (!context.mounted) return;
                              setModalState(() => isSubmitting = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          },
                        ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}