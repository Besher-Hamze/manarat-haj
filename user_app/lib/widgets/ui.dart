import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';

class FullLoader extends StatelessWidget {
  const FullLoader({super.key, this.message = 'جاري التحميل...'});
  final String message;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 44, height: 44, child: CircularProgressIndicator(color: ManaratTheme.forest, strokeWidth: 3)),
          const SizedBox(height: 14),
          Text(message, style: const TextStyle(color: ManaratTheme.mute, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.onPressed, this.busy = false, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
          : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (icon != null) ...[Icon(icon, size: 20, color: Colors.white), const SizedBox(width: 8)],
              Text(label, style: const TextStyle(color: Colors.white)),
            ]),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.title, this.subtitle, this.icon = Icons.inbox_outlined});
  final String title;
  final String? subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: ManaratTheme.forest),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            if (subtitle != null) Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(color: ManaratTheme.mute)),
          ],
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final map = {
      'PENDING': ['بانتظار المراجعة', Color(0xFFFEF3C7), Color(0xFF92400E)],
      'ACCEPTED': ['مقبول', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'CONFIRMED': ['مؤكد', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'INVOICED': ['فاتورة صادرة', Color(0xFFE0E7FF), Color(0xFF3730A3)],
      'REJECTED': ['مرفوض', Color(0xFFFEE2E2), Color(0xFF991B1B)],
      'CANCELLED': ['ملغى', Color(0xFFF3F4F6), Color(0xFF374151)],
      'COMPLETED': ['مكتمل', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'PUBLISHED': ['منشورة', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'DRAFT': ['مسودة', Color(0xFFF3F4F6), Color(0xFF374151)],
      'HAJJ': ['حج', Color(0xFF0F5C4C), Colors.white],
      'UMRAH': ['عمرة', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'MAKKAH': ['مكة', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'MADINAH': ['المدينة', Color(0xFFE0E7FF), Color(0xFF3730A3)],
      'JEDDAH': ['جدة', Color(0xFFF3F4F6), Color(0xFF374151)],
      'HOTEL': ['فندق', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'RESTAURANT': ['مطعم', Color(0xFFFEF3C7), Color(0xFF92400E)],
      'TRANSPORT': ['نقل', Color(0xFFE0E7FF), Color(0xFF3730A3)],
      'CAMP': ['مخيم', Color(0xFFD1FAE5), Color(0xFF065F46)],
      'SHOP': ['تسوق', Color(0xFFF3E8FF), Color(0xFF6B21A8)],
      'OTHER': ['مكان', Color(0xFFF3F4F6), Color(0xFF374151)],
    };
    final v = map[status] ?? [status, const Color(0xFFE8E4DC), const Color(0xFF5A5A5A)];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: v[1] as Color, borderRadius: BorderRadius.circular(99)),
      child: Text(v[0] as String, style: TextStyle(color: v[2] as Color, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}

class MediaImage extends StatelessWidget {
  const MediaImage({super.key, required this.url, this.height = 180, this.radius = 24});
  final String url;
  final double height;
  final double radius;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: url.isEmpty
            ? const _FallbackCover()
            : Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (c, child, n) => n == null ? child : const _FallbackCover(loading: true),
                errorBuilder: (c, e, s) => const _FallbackCover(),
              ),
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover({this.loading = false});
  final bool loading;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [ManaratTheme.forestDark, ManaratTheme.forestMid], begin: Alignment.topRight, end: Alignment.bottomLeft),
      ),
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.mosque, color: ManaratTheme.goldSoft, size: 48),
      ),
    );
  }
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, i) => Container(
        height: 210,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: const Center(child: CircularProgressIndicator(color: ManaratTheme.forest)),
      ),
    );
  }
}

String coverOf(Map item) {
  final imgs = item['images'] as List?;
  if (imgs != null && imgs.isNotEmpty) return ApiClient.instance.media(imgs.first);
  final hotels = item['hotels'] as List?;
  if (hotels != null && hotels.isNotEmpty) {
    final himgs = hotels.first['images'] as List?;
    if (himgs != null && himgs.isNotEmpty) return ApiClient.instance.media(himgs.first);
  }
  return '';
}

String cityAr(String? c) {
  switch (c) {
    case 'MAKKAH':
      return 'مكة المكرمة';
    case 'MADINAH':
      return 'المدينة المنورة';
    case 'JEDDAH':
      return 'جدة';
    default:
      return c ?? '';
  }
}

String placeKindAr(String? k) {
  switch (k) {
    case 'RESTAURANT':
      return 'مطعم';
    case 'TRANSPORT':
      return 'نقل';
    case 'CAMP':
      return 'مخيم';
    case 'SHOP':
      return 'تسوق';
    case 'OTHER':
      return 'مكان';
    default:
      return 'فندق';
  }
}

IconData placeKindIcon(String? k) {
  switch (k) {
    case 'RESTAURANT':
      return Icons.restaurant_outlined;
    case 'TRANSPORT':
      return Icons.directions_bus_outlined;
    case 'CAMP':
      return Icons.night_shelter_outlined;
    case 'SHOP':
      return Icons.storefront_outlined;
    case 'OTHER':
      return Icons.place_outlined;
    default:
      return Icons.hotel_outlined;
  }
}
