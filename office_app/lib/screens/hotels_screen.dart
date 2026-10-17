import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'hotel_form.dart';

class HotelsScreen extends StatefulWidget {
  const HotelsScreen({super.key});
  @override
  State<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends State<HotelsScreen> {
  List items = [];
  bool loading = true;
  String? error;

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/hotels/mine');
      setState(() => items = res.data);
    } catch (_) {
      setState(() => error = 'تعذر تحميل الفنادق');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ManaratTheme.forest,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HotelForm())).then((_) => load()),
        icon: const Icon(Icons.add_a_photo_outlined, color: Colors.white),
        label: const Text('مكان جديد + صور', style: TextStyle(color: Colors.white)),
      ),
      body: loading
          ? const FullLoader(message: 'جاري تحميل الفنادق والأماكن...')
          : error != null
              ? EmptyView(title: error!)
              : items.isEmpty
                  ? const EmptyView(title: 'لا توجد أماكن بعد', subtitle: 'أضف فندقاً أو مطعماً أو مكاناً مع الصور', icon: Icons.hotel_outlined)
                  : RefreshIndicator(
                      onRefresh: load,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                        itemCount: items.length,
                        itemBuilder: (c, i) {
                          final h = items[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HotelForm(existing: Map<String, dynamic>.from(h)))).then((_) => load()),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MediaImage(url: coverOf(Map<String, dynamic>.from(h)), height: 150, radius: 24),
                                  ListTile(
                                    title: Text(h['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w900)),
                                    subtitle: Text('${placeKindAr(h['kind'])} • ${cityAr(h['city'])} • ${h['stars']}★'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                      onPressed: () async {
                                        await ApiClient.instance.dio.delete('/hotels/${h['id']}');
                                        load();
                                      },
                                    ),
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
