import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'package_form.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});
  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  List items = [];
  bool loading = true;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/packages/mine');
      setState(() => items = res.data);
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
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PackageForm())).then((_) => load()),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('باقة جديدة', style: TextStyle(color: Colors.white)),
      ),
      body: loading
          ? const FullLoader(message: 'جاري تحميل الباقات...')
          : items.isEmpty
              ? const EmptyView(title: 'لا توجد باقات', subtitle: 'أنشئ باقة واربط بها الفنادق والصور')
              : RefreshIndicator(
                  onRefresh: load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: items.length,
                    itemBuilder: (c, i) {
                      final p = items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: SizedBox(width: 72, child: MediaImage(url: coverOf(Map<String, dynamic>.from(p)), height: 72, radius: 14)),
                          title: Text(p['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w900)),
                          subtitle: Row(children: [StatusChip(p['status'] ?? ''), const SizedBox(width: 8), Text('${p['price']} ر.س')]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await ApiClient.instance.dio.delete('/packages/${p['id']}');
                              load();
                            },
                          ),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PackageForm(existing: Map<String, dynamic>.from(p)))).then((_) => load()),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
