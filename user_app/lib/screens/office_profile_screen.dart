import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/reviews.dart';
import 'hotel_details.dart';
import 'package_details.dart';
import 'thread_screen.dart';

class OfficeProfileScreen extends StatefulWidget {
  const OfficeProfileScreen({super.key, required this.id});
  final String id;
  @override
  State<OfficeProfileScreen> createState() => _OfficeProfileScreenState();
}

class _OfficeProfileScreenState extends State<OfficeProfileScreen> with SingleTickerProviderStateMixin {
  Map<String, dynamic>? office;
  bool loading = true;
  String? error;
  late final tabs = TabController(length: 6, vsync: this);

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/offices/public/${widget.id}');
      setState(() => office = Map<String, dynamic>.from(res.data));
    } catch (_) {
      setState(() => error = 'تعذر تحميل بيانات المكتب');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: FullLoader(message: 'جاري فتح المكتب...'));
    if (error != null || office == null) {
      return Scaffold(appBar: AppBar(), body: EmptyView(title: error ?? 'المكتب غير موجود'));
    }
    final o = office!;
    final ownerId = '${o['ownerId'] ?? ''}';
    final packages = (o['packages'] as List?) ?? [];
    final hotels = (o['hotels'] as List?) ?? [];
    final restaurants = (o['restaurants'] as List?) ?? [];
    final places = (o['places'] as List?) ?? [];
    final flights = (o['flights'] as List?) ?? [];

    return Scaffold(
      backgroundColor: ManaratTheme.cream,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            expandedHeight: 218,
            backgroundColor: ManaratTheme.forestDark,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [ManaratTheme.forestDark, ManaratTheme.forest], begin: Alignment.topRight, end: Alignment.bottomLeft),
                ),
                padding: const EdgeInsets.fromLTRB(20, 76, 20, 56),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o['name'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    Text('${o['city'] ?? ''} • ${o['address'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFE5E7EB))),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => tabs.animateTo(5),
                      child: RatingBadge(average: (o['ratingAverage'] as num?) ?? 0, count: (o['ratingCount'] as num?)?.toInt() ?? 0, light: true),
                    ),
                    const SizedBox(height: 8),
                    Text(o['description'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ),
            bottom: TabBar(
              controller: tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(fontWeight: FontWeight.w900),
              tabs: [
                Tab(text: 'الباقات (${packages.length})'),
                Tab(text: 'فنادق (${hotels.length})'),
                Tab(text: 'مطاعم (${restaurants.length})'),
                Tab(text: 'أماكن (${places.length})'),
                Tab(text: 'رحلات (${flights.length})'),
                Tab(text: 'التقييمات (${o['ratingCount'] ?? 0})'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: tabs,
          children: [
            _list(packages, empty: 'لا باقات منشورة حالياً', builder: (p) => _package(p)),
            _list(hotels, empty: 'لا فنادق بعد', builder: (h) => _place(h)),
            _list(restaurants, empty: 'لا مطاعم بعد', builder: (h) => _place(h)),
            _list(places, empty: 'لا أماكن إضافية بعد', builder: (h) => _place(h)),
            _list(flights, empty: 'لا رحلات مربوطة', builder: (f) => _flight(f)),
            OfficeReviewsTab(officeId: widget.id, onChanged: _refreshRating),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ownerId.isEmpty || ownerId == 'null'
              ? const SizedBox.shrink()
              : FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ThreadScreen(otherUserId: ownerId, title: o['name'] ?? 'المكتب')),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                  label: const Text('راسل المكتب', style: TextStyle(color: Colors.white)),
                ),
        ),
      ),
    );
  }

  /// تحديث ملخص التقييم في الرأس بعد إضافة/تعديل تقييم، دون إعادة تحميل الصفحة كاملة.
  Future<void> _refreshRating() async {
    try {
      final res = await ApiClient.instance.dio.get('/offices/public/${widget.id}');
      final fresh = Map<String, dynamic>.from(res.data);
      if (mounted) {
        setState(() => office = {...?office, 'ratingAverage': fresh['ratingAverage'], 'ratingCount': fresh['ratingCount']});
      }
    } catch (_) {}
  }

  Widget _list(List items, {required String empty, required Widget Function(Map<String, dynamic>) builder}) {
    if (items.isEmpty) return EmptyView(title: empty, icon: Icons.inbox_outlined);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: items.length,
      itemBuilder: (_, i) => builder(Map<String, dynamic>.from(items[i])),
    );
  }

  Widget _package(Map<String, dynamic> p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PackageDetails(id: '${p['id']}'))),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              SizedBox(width: 118, child: MediaImage(url: coverOf(p), height: 96, radius: 22)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    StatusChip(p['type'] ?? ''),
                    const SizedBox(height: 6),
                    Text(p['title'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                    Text('${p['durationDays']} أيام • ${p['price']} ر.س', style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _place(Map<String, dynamic> h) {
    final kind = '${h['kind'] ?? 'HOTEL'}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HotelDetails(hotel: h))),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              SizedBox(width: 118, child: MediaImage(url: coverOf(h), height: 96, radius: 22)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(placeKindIcon(kind), size: 16, color: ManaratTheme.forest),
                      const SizedBox(width: 4),
                      StatusChip(kind),
                      const Spacer(),
                      if ('${h['stars']}' != '0') Text('${h['stars']}★', style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.forest)),
                    ]),
                    const SizedBox(height: 6),
                    Text(h['name'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                    Text('${cityAr(h['city'])}${kind == 'HOTEL' && h['pricePerNight'] != null ? ' • ${h['pricePerNight']} ر.س' : kind == 'RESTAURANT' && h['pricePerNight'] != null ? ' • من ${h['pricePerNight']} ر.س' : ''}',
                        style: const TextStyle(color: ManaratTheme.mute, fontSize: 12)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _flight(Map<String, dynamic> f) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          const CircleAvatar(backgroundColor: Color(0xFFD1FAE5), child: Icon(Icons.flight_takeoff, color: ManaratTheme.forest)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${f['airline']} ${f['flightNumber']}', style: const TextStyle(fontWeight: FontWeight.w800, color: ManaratTheme.ink)),
              Text('${f['departureAirport']} → ${f['arrivalAirport']}', style: const TextStyle(color: ManaratTheme.mute)),
            ]),
          ),
          Text('${f['price'] ?? ''} ر.س', style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
