import 'package:flutter/material.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> fav = [
      {'name': 'Mochi', 'breed': 'Persian', 'age': '2 Tahun', 'status': 'Tersedia', 'desc': 'Kucing manis, bulu lembut, suka bermain.', 'image_url': 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=400'},
      {'name': 'Luna', 'breed': 'Golden Retriever', 'age': '1 Tahun', 'status': 'Tersedia', 'desc': 'Anjing setia, ramah anak, sudah divaksin.', 'image_url': 'https://images.unsplash.com/photo-1552053831-71594a27632d?w=400'},
      {'name': 'Bubu', 'breed': 'Anggora', 'age': '8 Bulan', 'status': 'Tersedia', 'desc': 'Kucing putih aktif dan sangat lucu.', 'image_url': 'https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=400'},
      {'name': 'Rocky', 'breed': 'Husky', 'age': '3 Tahun', 'status': 'Tersedia', 'desc': 'Husky energik, butuh pemilik aktif.', 'image_url': 'https://images.unsplash.com/photo-1605568427561-40dd23c2acea?w=400'},
    ];

    final w = MediaQuery.of(context).size.width;
    final cols = w > 1100 ? 4 : w > 750 ? 3 : 2;
    final cardW = (w - 40 - 12.0 * (cols - 1)) / cols;
    final ratio = cardW / 320.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(backgroundColor: const Color(0xFFFDFBF7), elevation: 0, title: const Text('Hewan Favorit', style: TextStyle(color: Color(0xFF121C2C), fontWeight: FontWeight.bold))),
      body: GridView.builder(padding: const EdgeInsets.all(20),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: ratio),
        itemCount: fav.length,
        itemBuilder: (c, i) {
          final p = fav[i];
          return Material(color: Colors.white, borderRadius: BorderRadius.circular(20), child: InkWell(borderRadius: BorderRadius.circular(20), splashColor: const Color(0xFFFF6B4A).withOpacity(0.1),
            onTap: () => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('Ajukan adopsi ${p['name']}!'))),
            child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: const Color(0xFFFF6B4A).withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Stack(children: [
                  ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), child: Image.network(p['image_url'] as String, height: 140, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(height: 140, color: const Color(0xFFE7EEFF), child: const Icon(Icons.pets, size: 48, color: Color(0xFFFF6B4A))))),
                  Positioned(top: 8, right: 8, child: Container(width: 32, height: 32, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.favorite, color: Color(0xFFFF6B4A), size: 18))),
                ]),
                Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['name'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF121C2C))),
                  const SizedBox(height: 4),
                  Text('${p['breed']} • ${p['age']}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  const SizedBox(height: 6),
                  Text(p['desc'] as String, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF59413C), height: 1.3)),
                  const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFE6F7ED), borderRadius: BorderRadius.circular(8)), child: Text(p['status'] as String, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF276749)))),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('Ajukan adopsi ${p['name']}!'))), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B4A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: const Text('Ajukan Adopsi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))),
                ])),
              ]))));
        }),
    );
  }
}