import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/paw_button.dart';
import '../widgets/paw_card.dart';
import '../utils/api_helper.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.user['name'] ?? '');
  late final TextEditingController _email = TextEditingController(text: widget.user['email'] ?? '');
  late final TextEditingController _phone = TextEditingController(text: widget.user['phone'] ?? '');
  late final TextEditingController _address = TextEditingController(text: widget.user['address'] ?? '');
  bool isSaving = false;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _phone.dispose(); _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.isEmpty || _email.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama & email wajib diisi!')));
      return;
    }
    setState(() => isSaving = true);
    try {
      final url = Uri.parse('${getBaseUrl()}/update_profile.php');
      final res = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': widget.user['id'],
          'name': _name.text.trim(),
          'email': _email.text.trim(),
          'phone': _phone.text.trim(),
          'address': _address.text.trim(),
        }),
      );
      if (!mounted) return;
      setState(() => isSaving = false);
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui! ✅'), backgroundColor: AppColors.success));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Gagal')));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Edit Profil'), backgroundColor: AppColors.background, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: PawCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: Text('📝', style: TextStyle(fontSize: 40))),
              const SizedBox(height: 20),
              _field('Nama Lengkap', _name, Icons.person_outline),
              const SizedBox(height: 14),
              _field('Email', _email, Icons.email_outlined),
              const SizedBox(height: 14),
              _field('Nomor HP', _phone, Icons.phone_outlined),
              const SizedBox(height: 14),
              _field('Alamat', _address, Icons.location_on_outlined, maxLines: 2),
              const SizedBox(height: 24),
              PawButton(label: 'Simpan Perubahan', icon: Icons.save, isLoading: isSaving, width: double.infinity, height: 52, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}