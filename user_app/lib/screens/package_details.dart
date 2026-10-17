import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'hotel_details.dart';
import 'booking_form.dart';
import 'thread_screen.dart';

class PackageDetails extends StatefulWidget {
  const PackageDetails({super.key, required this.id});
  final String id;
  @override
  State<PackageDetails> createState() => _PackageDetailsState();
}

class _PackageDetailsState extends State<PackageDetails> {
  Map<String, dynamic>? pkg;
  bool loading = true;
  String? error;
  int photo = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final r = await ApiClient.instance.dio.get('/packages/${widget.id}');
      setState(() => pkg = Map<String, dynamic>.from(r.data));
    } catch (_) {
      setState(() => error = 'تعذر تحميل تفاصيل الباقة');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  List<String> get photos {
    if (pkg == null) return [];
    final imgs = ((pkg!['images'] as List?) ?? []).map((e) => ApiClient.instance.media('$e')).where((e) => e.isNotEmpty).toList();
    if (imgs.isNotEmpty) return imgs;
    final cover = coverOf(pkg!);
    return cover.isEmpty ? <String>[] : [cover];
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(backgroundColor: ManaratTheme.cream, body: FullLoader(message: 'جاري تحميل تفاصيل الباقة...'));
    }
    if (error != null || pkg == null) {
      return Scaffold(appBar: AppBar(), body: EmptyView(title: error ?? 'غير موجودة'));
    }
    final hotels = (pkg!['hotels'] as List?) ?? [];
    final flights = (pkg!['flights'] as List?) ?? [];
    final includes = (pkg!['includes'] as List?) ?? [];
    final office = pkg!['office'] as Map?;
    final ownerId = '${office?['ownerId'] ?? office?['owner']?['id'] ?? ''}';
    final gallery = photos;

    return Scaffold(
      backgroundColor: ManaratTheme.cream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: ManaratTheme.forestDark,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (gallery.isEmpty)
                    const MediaImage(url: '', height: 300, radius: 0)
                  else
                    PageView.builder(
                      itemCount: gallery.length,
                      onPageChanged: (i) => setState(() => photo = i),
                      itemBuilder: (_, i) => MediaImage(url: gallery[i], height: 300, radius: 0),
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x66000000), Colors.transparent, Color(0xE6083D33)],
                      ),
                    ),
                  ),
                  if (gallery.length > 1)
                    Positioned(
                      bottom: 86,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          gallery.length,
                          (i) => Container(
                            width: i == photo ? 18 : 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i == photo ? Colors.white : Colors.white54,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 20,
                    left: 20,
                    bottom: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusChip(pkg!['type'] ?? ''),
                        const SizedBox(height: 8),
                        Text(pkg!['title'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.3)),
                        Text(office?['name'] ?? '', style: const TextStyle(color: Color(0xFFE5E7EB), fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -22),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: Row(
                  children: [
                    _stat('السعر', '${pkg!['price']}', 'ر.س'),
                    _div(),
                    _stat('المدة', '${pkg!['durationDays']}', 'يوم'),
                    _div(),
                    _stat('السفر', '${pkg!['startDate']}', ''),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 130),
            sliver: SliverList.list(children: [
              _section('عن الباقة'),
              Text(pkg!['description'] ?? '', style: const TextStyle(color: ManaratTheme.mute, height: 1.7, fontSize: 15)),
              const SizedBox(height: 18),
              if (includes.isNotEmpty) ...[
                _section('ماذا تشمل الباقة'),
                ...includes.map((e) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: Color(0xFFD1FAE5),
                          child: Icon(Icons.check_rounded, size: 16, color: ManaratTheme.forest),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text('$e', style: const TextStyle(fontWeight: FontWeight.w700, color: ManaratTheme.ink))),
                      ]),
                    )),
                const SizedBox(height: 10),
              ],
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const CircleAvatar(backgroundColor: Color(0xFFD1FAE5), child: Icon(Icons.apartment, color: ManaratTheme.forest)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(office?['name'] ?? 'المكتب', style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                        Text(office?['city'] ?? '', style: const TextStyle(color: ManaratTheme.mute)),
                      ]),
                    ),
                    if (ownerId.isNotEmpty && ownerId != 'null')
                      TextButton.icon(
                        onPressed: () => _openChat(ownerId, office?['name'] ?? 'المكتب'),
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: const Text('راسل'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _section('الفنادق والإقامة'),
              if (hotels.isEmpty) const Text('لم تُربط فنادق بهذه الباقة', style: TextStyle(color: ManaratTheme.mute)),
              ...hotels.map((h) {
                final map = Map<String, dynamic>.from(h);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HotelDetails(hotel: map))),
                    child: Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          SizedBox(width: 112, child: MediaImage(url: coverOf(map), height: 104, radius: 20)),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(h['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                                Text('${cityAr(h['city'])} • ${h['stars']} نجوم', style: const TextStyle(color: ManaratTheme.mute)),
                                const SizedBox(height: 6),
                                Text('${h['pricePerNight']} ر.س / ليلة', style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w900)),
                              ]),
                            ),
                          ),
                          const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.chevron_left, color: ManaratTheme.mute)),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              _section('الرحلات الجوية'),
              if (flights.isEmpty) const Text('لا رحلات مربوطة', style: TextStyle(color: ManaratTheme.mute)),
              ...flights.map((f) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      const CircleAvatar(backgroundColor: Color(0xFFD1FAE5), child: Icon(Icons.flight_takeoff, color: ManaratTheme.forest)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${f['airline']} ${f['flightNumber']}', style: const TextStyle(fontWeight: FontWeight.w800, color: ManaratTheme.ink)),
                          Text('${f['departureAirport']} → ${f['arrivalAirport']}', style: const TextStyle(color: ManaratTheme.mute)),
                        ]),
                      ),
                    ]),
                  )),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: Material(
        elevation: 12,
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(
              children: [
                if (ownerId.isNotEmpty && ownerId != 'null')
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openChat(ownerId, office?['name'] ?? 'المكتب'),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('راسل المكتب'),
                    ),
                  ),
                if (ownerId.isNotEmpty && ownerId != 'null') const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingForm(package: pkg!))),
                    icon: const Icon(Icons.event_available_rounded, color: Colors.white),
                    label: const Text('طلب حجز', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openChat(String ownerId, String title) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ThreadScreen(otherUserId: ownerId, title: title)));
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Container(width: 4, height: 18, decoration: BoxDecoration(color: ManaratTheme.forest, borderRadius: BorderRadius.circular(8))),
          const SizedBox(width: 8),
          Text(t, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: ManaratTheme.ink)),
        ]),
      );

  Widget _stat(String k, String v, String u) => Expanded(
        child: Column(children: [
          Text(k, style: const TextStyle(color: ManaratTheme.mute, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: v, style: const TextStyle(color: ManaratTheme.ink, fontWeight: FontWeight.w900, fontSize: 16)),
              if (u.isNotEmpty) TextSpan(text: ' $u', style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w800, fontSize: 12)),
            ]),
            textAlign: TextAlign.center,
          ),
        ]),
      );

  Widget _div() => Container(width: 1, height: 38, color: ManaratTheme.line);
}
