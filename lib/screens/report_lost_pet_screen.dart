import 'package:flutter/material.dart';

class ReportLostPetScreen extends StatefulWidget {
  final bool isFound; // true = hewan ditemukan, false = hewan hilang

  const ReportLostPetScreen({super.key, required this.isFound});

  @override
  State<ReportLostPetScreen> createState() => _ReportLostPetScreenState();
}

class _ReportLostPetScreenState extends State<ReportLostPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();
  final contactController = TextEditingController();
  String selectedType = 'Kucing';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDFBF7),
        elevation: 0,
        title: Text(
          widget.isFound ? 'Lapor Hewan Ditemukan' : 'Lapor Hewan Hilang',
          style: const TextStyle(
            color: Color(0xFF121C2C),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF121C2C)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.isFound ? const Color(0xFFE6F7ED) : const Color(0xFFFFE8A3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.isFound ? Icons.check_circle : Icons.warning,
                      color: widget.isFound ? const Color(0xFF276749) : const Color(0xFF9C6500),
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.isFound
                            ? 'Terima kasih! Laporan Anda akan membantu pemilik menemukan hewannya.'
                            : 'Jangan khawatir! Komunitas kami akan membantu mencari hewan Anda.',
                        style: TextStyle(
                          color: widget.isFound ? const Color(0xFF276749) : const Color(0xFF9C6500),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Upload Foto
              Center(
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur upload foto akan segera hadir!')),
                    );
                  },
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: widget.isFound ? const Color(0xFF48BB78) : const Color(0xFFFF6B4A),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo,
                          size: 48,
                          color: widget.isFound ? const Color(0xFF48BB78) : const Color(0xFFFF6B4A),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tambah Foto',
                          style: TextStyle(
                            color: widget.isFound ? const Color(0xFF48BB78) : const Color(0xFFFF6B4A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              const Text(
                'Informasi Hewan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF121C2C),
                ),
              ),
              const SizedBox(height: 16),

              // Nama Hewan
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Hewan (jika ada)',
                  prefixIcon: const Icon(Icons.pets, color: Color(0xFFFF6B4A)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Jenis Hewan
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedType,
                    isExpanded: true,
                    items: ['Kucing', 'Anjing', 'Kelinci', 'Burung', 'Lainnya'].map((String item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedType = value!;
                      });
                    },
                    icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFFF6B4A)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Deskripsi
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Deskripsi (ciri-ciri, warna, dll)',
                  prefixIcon: const Icon(Icons.description, color: Color(0xFFFF6B4A)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Deskripsi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Lokasi
              TextFormField(
                controller: locationController,
                decoration: InputDecoration(
                  labelText: 'Lokasi Terakhir Terlihat',
                  prefixIcon: const Icon(Icons.location_on, color: Color(0xFFFF6B4A)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lokasi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Kontak
              TextFormField(
                controller: contactController,
                decoration: InputDecoration(
                  labelText: 'Nomor Kontak',
                  prefixIcon: const Icon(Icons.phone, color: Color(0xFFFF6B4A)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nomor kontak tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Tombol Kirim
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(widget.isFound ? 'Laporan hewan ditemukan terkirim!' : 'Laporan hewan hilang terkirim!'),
                          backgroundColor: const Color(0xFF48BB78),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isFound ? const Color(0xFF48BB78) : const Color(0xFFFF6B4A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    widget.isFound ? 'Kirim Laporan' : 'Kirim Laporan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}