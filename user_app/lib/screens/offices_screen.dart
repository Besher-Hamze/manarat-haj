import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/reviews.dart';
import 'office_profile_screen.dart';

class OfficesScreen extends StatefulWidget {
  const OfficesScreen({super.key});
  @override
  State<OfficesScreen> createState() => _OfficesScreenState();
}

class _OfficesScreenState extends State<OfficesScreen> {
  List items = [];
  bool loading = true;
  String? error;
  String q = '';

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
      final res = await ApiClient.instance.dio.get('/offices/public');
      setState(() => items = res.data is List ? res.data : []);
    } catch (_) {
      setState(() => error = 'تعذر تحميل المكاتب');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = items.where((o) {
      if (q.trim().isEmpty) return true;
      final hay = '${o['name'] ?? ''} ${o['city'] ?? ''} ${o['address'] ?? ''}'.toLowerCase();
      return hay.contains(q.trim().toLowerCase());
    }).toList();
    return Scaffold(
      backgroundColor: ManaratTheme.cream,
      body: RefreshIndicator(
        color: ManaratTheme.forest,
        onRefresh: load,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 54, 20, 22),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [ManaratTheme.forestDark, ManaratTheme.forest], begin: Alignment.topRight, end: Alignment.bottomLeft),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('المكاتب المعتمدة', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    const Text('اختر مكتباً وشاهد باقاته وفنادقه ومطاعمة وأماكنه', style: TextStyle(color: Color(0xFFE5E7EB))),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: (v) => setState(() => q = v),
                      style: const TextStyle(color: ManaratTheme.ink),
                      decoration: InputDecoration(
                        hintText: 'ابحث باسم المكتب أو المدينة',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (loading)
              const SliverFillRemaining(child: FullLoader(message: 'جاري تحميل المكاتب...'))
            else if (error != null)
              SliverFillRemaining(child: EmptyView(title: error!, icon: Icons.wifi_off_rounded))
            else if (filtered.isEmpty)
              const SliverFillRemaining(child: EmptyView(title: 'لا توجد مكاتب', subtitle: 'لا مكاتب معتمدة مطابقة للبحث', icon: Icons.apartment_outlined))
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => OfficeCard(office: Map<String, dynamic>.from(filtered[i])),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class OfficeCard extends StatelessWidget {
  const OfficeCard({super.key, required this.office, this.compact = false});
  final Map<String, dynamic> office;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final logo = ApiClient.instance.media('${office['logoUrl'] ?? ''}');
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 0 : 12, left: compact ? 10 : 0),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OfficeProfileScreen(id: '${office['id']}'))),
        child: Container(
          width: compact ? 220 : null,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: compact ? 22 : 26,
                    backgroundColor: const Color(0xFFD1FAE5),
                    backgroundImage: logo.isNotEmpty ? NetworkImage(logo) : null,
                    child: logo.isEmpty ? const Icon(Icons.apartment_rounded, color: ManaratTheme.forest) : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(office['name'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                      Text(office['city'] ?? '', style: const TextStyle(color: ManaratTheme.mute, fontSize: 12)),
                      const SizedBox(height: 2),
                      RatingBadge(average: (office['ratingAverage'] as num?) ?? 0, count: (office['ratingCount'] as num?)?.toInt() ?? 0),
                    ]),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _mini('${office['packagesCount'] ?? 0} باقة'),
                  _mini('${office['placesCount'] ?? 0} مكان'),
                  _mini('${office['flightsCount'] ?? 0} رحلة'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mini(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(99)),
        child: Text(t, style: const TextStyle(color: ManaratTheme.forestDark, fontWeight: FontWeight.w800, fontSize: 11)),
      );
}
