import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'booking_details.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  List items = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/bookings');
      setState(() => items = res.data);
    } catch (_) {
      setState(() => error = 'تعذر تحميل الحجوزات');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حجوزاتي')),
      body: loading
          ? const FullLoader(message: 'جاري تحميل حجوزاتك...')
          : error != null
              ? EmptyView(title: error!, icon: Icons.wifi_off)
              : items.isEmpty
                  ? const EmptyView(title: 'لا توجد حجوزات بعد', subtitle: 'اختر باقة وأرسل طلبك', icon: Icons.bookmark_added_outlined)
                  : RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final b = items[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              title: Text(b['package']?['title'] ?? 'حجز', style: const TextStyle(fontWeight: FontWeight.w900)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  StatusChip(b['status'] ?? ''),
                                  const SizedBox(height: 6),
                                  Text('السفر ${b['travelDate']} — العودة ${b['returnDate']}', style: const TextStyle(color: ManaratTheme.mute)),
                                ]),
                              ),
                              trailing: Text('${b['totalPrice']} ر.س', style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.forest)),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingDetails(id: b['id']))).then((_) => refresh()),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
