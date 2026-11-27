import 'package:flutter/material.dart';

class PetCareDetailScreen extends StatelessWidget {
  final Map<String, dynamic> pet;

  const PetCareDetailScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFFFDFBF7),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                pet['image_url'] ?? '',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFE7EEFF),
                    child: const Icon(Icons.pets, size: 100, color: Color(0xFFFF6B4A)),
                  );
                },
              ),
            ),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Color(0xFF121C2C)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Dasar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          pet['name'] ?? 'Tanpa Nama',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF121C2C),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F7ED),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: Color(0xFF276749)),
                            const SizedBox(width: 4),
                            Text(
                              pet['status'] ?? 'Sehat',
                              style: const TextStyle(
                                color: Color(0xFF276749),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${pet['breed'] ?? '-'} • ${pet['age'] ?? '-'} • ${pet['gender'] ?? '-'}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard('Berat', pet['weight'] ?? '-', Icons.monitor_weight, const Color(0xFFFF6B4A)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Umur', pet['age'] ?? '-', Icons.cake, const Color(0xFF48BB78)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Vaksin', '15 Des', Icons.vaccines, const Color(0xFF2196F3)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Jadwal Perawatan
                  const Text(
                    'Jadwal Perawatan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF121C2C),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildScheduleCard('Makan Pagi', '07:00', Icons.restaurant, const Color(0xFFFF6B4A)),
                  const SizedBox(height: 8),
                  _buildScheduleCard('Makan Malam', '18:00', Icons.restaurant, const Color(0xFFFF6B4A)),
                  const SizedBox(height: 8),
                  _buildScheduleCard('Mandi', 'Minggu, 09:00', Icons.bathtub, const Color(0xFF2196F3)),
                  const SizedBox(height: 8),
                  _buildScheduleCard('Vaksin', '15 Des 2026', Icons.vaccines, const Color(0xFF48BB78)),
                  const SizedBox(height: 32),

                  // Rekam Medis
                  const Text(
                    'Rekam Medis',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF121C2C),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildMedicalRecord('Vaksin Rabies', '15 Jun 2026', 'Dr. Andi', const Color(0xFF48BB78)),
                  const SizedBox(height: 8),
                  _buildMedicalRecord('Check-up Rutin', '20 Mei 2026', 'Dr. Budi', const Color(0xFF2196F3)),
                  const SizedBox(height: 8),
                  _buildMedicalRecord('Obat Cacing', '10 Apr 2026', 'Dr. Andi', const Color(0xFFFF6B4A)),
                  const SizedBox(height: 32),

                  // Tombol Aksi
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton('Tambah Jadwal', Icons.add, const Color(0xFFFF6B4A), () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Fitur tambah jadwal akan segera hadir!')),
                          );
                        }),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton('Edit Profil', Icons.edit, const Color(0xFF2196F3), () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Fitur edit profil akan segera hadir!')),
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(String title, String time, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF121C2C),
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: true,
            onChanged: (value) {},
            activeThumbColor: color,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalRecord(String title, String date, String doctor, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.medical_services, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF121C2C),
                  ),
                ),
                Text(
                  '$date • $doctor',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: color),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}