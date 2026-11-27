import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/api_helper.dart';
import 'pet_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> user; // ✅ DITAMBAHKAN
  const HomeScreen({super.key, required this.user}); // ✅ DITAMBAHKAN required

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> pets = [];
  bool isLoading = true;
  String selectedCategory = 'Semua';
  final List<String> categories = ['Semua', 'Kucing', 'Anjing', 'Kelinci'];

  final List<Map<String, dynamic>> featuredPets = [
    {'name': 'Mochi', 'breed': 'Persian', 'age': '2 Tahun', 'desc': 'Manis & lembut', 'image_url': 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=400'},
    {'name': 'Luna', 'breed': 'Golden', 'age': '1 Tahun', 'desc': 'Setia & ramah', 'image_url': 'https://images.unsplash.com/photo-1552053831-71594a27632d?w=400'},
    {'name': 'Bubu', 'breed': 'Anggora', 'age': '8 Bulan', 'desc': 'Aktif & lucu', 'image_url': 'https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=400'},
    {'name': 'Rocky', 'breed': 'Husky', 'age': '3 Tahun', 'desc': 'Energik', 'image_url': 'https://images.unsplash.com/photo-1605568427561-40dd23c2acea?w=400'},
    {'name': 'Ciko', 'breed': 'Holland Lop', 'age': '6 Bulan', 'desc': 'Menggemaskan', 'image_url': 'https://images.unsplash.com/photo-1585110396000-c9ffd4e4b308?w=400'},
    {'name': 'Milo', 'breed': 'Maine Coon', 'age': '1 Tahun', 'desc': 'Santai & besar', 'image_url': 'https://images.unsplash.com/photo-1574151351569-8ce5d997f8c4?w=400'},
  ];

  @override
  void initState() {
    super.initState();
    fetchPets();
  }

  Future<void> fetchPets({String category = ''}) async {
    try {
      var url = Uri.parse('${getBaseUrl()}/get_pets.php');
      if (category.isNotEmpty && category != 'Semua') url = url.replace(queryParameters: {'category': category});
      final response = await http.get(url);
      if (response.statusCode == 200) {
        if (!mounted) return;
        setState(() { pets = jsonDecode(response.body); isLoading = false; });
      } else { if (!mounted) return; setState(() => isLoading = false); }
    } catch (e) { if (!mounted) return; setState(() => isLoading = false); debugPrint('$e'); }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w > 1100 ? 4 : w > 750 ? 3 : 2;
    final cardW = (w - 40 - 12.0 * (cols - 1)) / cols;
    final ratio = cardW / 280.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B4A)))
            : CustomScrollView(slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(child: _buildHeroBanner()),
                SliverToBoxAdapter(child: _buildCategories()),
                SliverToBoxAdapter(child: _buildFeatured()),
                SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 10), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Siap Diadopsi Hari Ini', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF121C2C))),
                  Text('${pets.length} hewan', style: const TextStyle(fontSize: 14, color: Color(0xFF59413C))),
                ]))),
                SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: ratio),
                  delegate: SliverChildBuilderDelegate((c, i) => _buildPetCard(pets[i]), childCount: pets.length),
                )),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ]),
      ),
    );
  }

  Widget _buildFeatured() {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('⭐ Featured Pets', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF121C2C))),
        TextButton(onPressed: () {}, child: const Text('Lihat Semua', style: TextStyle(color: Color(0xFFFF6B4A)))),
      ]),
      const SizedBox(height: 12),
      SizedBox(height: 190, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: featuredPets.length,
        itemBuilder: (c, i) {
          final p = featuredPets[i];
          return Container(width: 150, margin: EdgeInsets.only(right: i < featuredPets.length - 1 ? 12 : 0),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: const Color(0xFFFF6B4A).withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, 4))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), child: Image.network(p['image_url'] as String, height: 110, width: 150, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(height: 110, color: const Color(0xFFE7EEFF), child: const Icon(Icons.pets, color: Color(0xFFFF6B4A))))),
              Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF121C2C))),
                Text('${p['breed']} • ${p['age']}', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                Text(p['desc'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFFFF6B4A), fontWeight: FontWeight.w600)),
              ])),
            ]));
        })),
    ]));
  }

  Widget _buildHeader() {
    return Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 12), child: Row(children: [
      Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFFFF6B4A), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.pets, color: Colors.white, size: 24)),
      const SizedBox(width: 12),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PawPals', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFFAE3115))),
        Row(children: [Icon(Icons.location_on, size: 12, color: Color(0xFF59413C)), SizedBox(width: 4), Text('Jakarta Selatan', style: TextStyle(fontSize: 12, color: Color(0xFF59413C)))]),
      ])),
      Container(width: 44, height: 44, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.notifications_outlined, color: Color(0xFF2D3748), size: 22)),
    ]));
  }

  Widget _buildHeroBanner() {
    return Container(margin: const EdgeInsets.symmetric(horizontal: 20), height: 160, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFF8A65), Color(0xFFFFAB91), Color(0xFFFFCCBC)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(32)),
      child: Stack(children: [
        Positioned(right: -30, bottom: -30, child: Icon(Icons.pets, size: 200, color: Colors.white.withValues(alpha: 0.2))),
        Positioned(left: 20, top: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Temukan Sahabat\nBaru Anda! 🐾', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9999)), child: const Text('Mulai Adopsi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFAE3115)))),
        ])),
      ]));
  }

  Widget _buildCategories() {
    return SizedBox(height: 50, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), itemCount: categories.length,
      itemBuilder: (c, i) {
        final cat = categories[i];
        final sel = selectedCategory == cat;
        return GestureDetector(onTap: () { setState(() { selectedCategory = cat; isLoading = true; }); fetchPets(category: cat); },
          child: Container(margin: const EdgeInsets.only(right: 10), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: sel ? const Color(0xFFFF6B4A) : Colors.white, borderRadius: BorderRadius.circular(9999), border: Border.all(color: sel ? const Color(0xFFFF6B4A) : const Color(0xFF2D3748).withValues(alpha: 0.1))),
            child: Text(cat, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: sel ? Colors.white : const Color(0xFF2D3748)))));
      }));
  }

  Widget _buildPetCard(dynamic pet) {
    return Material(color: Colors.white, borderRadius: BorderRadius.circular(24), child: InkWell(borderRadius: BorderRadius.circular(24), splashColor: const Color(0xFFFF6B4A).withValues(alpha: 0.1),
      // ✅ DITAMBAHKAN: user: widget.user
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PetDetailScreen(pet: pet, user: widget.user))),
      child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: const Color(0xFFFF6B4A).withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 4))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), child: Image.network(pet['image_url'] ?? '', height: 130, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(height: 130, color: const Color(0xFFE7EEFF), child: const Icon(Icons.pets, size: 48, color: Color(0xFFFF6B4A))))),
            Positioned(top: 8, right: 8, child: Container(width: 32, height: 32, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.favorite_border, color: Color(0xFFFF6B4A), size: 18))),
          ]),
          Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pet['name'] ?? 'Tanpa Nama', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF121C2C))),
            const SizedBox(height: 4),
            Text('${pet['breed'] ?? '-'} • ${pet['age'] ?? '-'}', style: const TextStyle(fontSize: 12, color: Color(0xFF59413C))),
            const SizedBox(height: 6),
            Text(pet['description'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.grey[600], height: 1.3)),
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFE6F7ED), borderRadius: BorderRadius.circular(9999)), child: Text(pet['status'] ?? 'Tersedia', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF276749)))),
          ])),
        ]))));
  }
}