import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'compare_screen.dart';
import 'office_profile_screen.dart';
import 'offices_screen.dart';
import 'package_details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List packages = [];
  List offices = [];
  String type = '';
  bool loading = true;
  String? error;
  final selected = <String>{};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        ApiClient.instance.dio.get('/packages', queryParameters: {if (type.isNotEmpty) 'type': type}),
        ApiClient.instance.dio.get('/offices/public'),
      ]);
      setState(() {
        packages = results[0].data is List ? results[0].data : [];
        offices = results[1].data is List ? results[1].data : [];
      });
    } catch (_) {
      setState(() => error = 'تعذر تحميل الباقات. تحقق من عنوان الخادم.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<Session>().user?['fullName'] ?? 'ضيف منارة';
    return Scaffold(
      body: RefreshIndicator(
        color: ManaratTheme.forest,
        onRefresh: load,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 54, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [ManaratTheme.forestDark, ManaratTheme.forest], begin: Alignment.topRight, end: Alignment.bottomLeft),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('منارة الحج والعمرة', style: TextStyle(color: Color(0xFFF3D27A), fontWeight: FontWeight.w800)),
                    Text('حياك الله، $name', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    const Text('اختر باقتك، قارن الأسعار، وأتمم حجزك بثقة.', style: TextStyle(color: Color(0xFFE5E7EB))),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _chip('الكل', type.isEmpty, () { type = ''; load(); }),
                        _chip('عمرة', type == 'UMRAH', () { type = 'UMRAH'; load(); }),
                        _chip('حج', type == 'HAJJ', () { type = 'HAJJ'; load(); }),
                        const Spacer(),
                        if (selected.length >= 2)
                          TextButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CompareScreen(ids: selected.toList()))),
                            child: const Text('مقارنة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (offices.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('المكاتب المعتمدة', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: ManaratTheme.ink)),
                          const Spacer(),
                          TextButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OfficesScreen())),
                            child: const Text('عرض الكل'),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 184,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: offices.length,
                          itemBuilder: (_, i) => OfficeCard(office: Map<String, dynamic>.from(offices[i]), compact: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (loading)
              const SliverFillRemaining(child: FullLoader(message: 'جاري تحميل الباقات...'))
            else if (error != null)
              SliverFillRemaining(child: EmptyView(title: error!, icon: Icons.wifi_off_rounded))
            else if (packages.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 24, 16, 40),
                  child: EmptyView(title: 'لا توجد باقات حالياً', subtitle: 'تصفح المكاتب أعلاه أو عد لاحقاً', icon: Icons.explore_outlined),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.builder(
                  itemCount: packages.length,
                  itemBuilder: (context, i) {
                    final p = packages[i];
                    final id = p['id'] as String;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PackageDetails(id: id))),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 8))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  MediaImage(url: coverOf(p), height: 168, radius: 28),
                                  Positioned(top: 12, right: 12, child: StatusChip(p['type'] ?? '')),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.white,
                                      child: Checkbox(
                                        value: selected.contains(id),
                                        onChanged: (v) => setState(() => v == true ? selected.add(id) : selected.remove(id)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: ManaratTheme.ink)),
                                    InkWell(
                                      onTap: () {
                                        final oid = p['office']?['id'];
                                        if (oid != null) {
                                          Navigator.push(context, MaterialPageRoute(builder: (_) => OfficeProfileScreen(id: '$oid')));
                                        }
                                      },
                                      child: Text(p['office']?['name'] ?? '', style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w700)),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.schedule, size: 16, color: ManaratTheme.forest),
                                        const SizedBox(width: 4),
                                        Text('${p['durationDays']} أيام', style: const TextStyle(color: ManaratTheme.ink)),
                                        const Spacer(),
                                        Text('${p['price']} ر.س', style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w900, fontSize: 18)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool on, VoidCallback tap) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: GestureDetector(
        onTap: tap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: on ? Colors.white : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: on ? Colors.white : Colors.white38),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: on ? ManaratTheme.forestDark : Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
