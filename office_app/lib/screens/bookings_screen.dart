import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'thread_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  List items = [];
  bool loading = true;
  String? actingId;

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/bookings');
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
    if (loading) return const FullLoader(message: 'جاري تحميل طلبات الحجز...');
    if (items.isEmpty) return const EmptyView(title: 'لا توجد حجوزات', icon: Icons.assignment_outlined);
    return RefreshIndicator(
      onRefresh: load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        itemBuilder: (c, i) {
          final b = items[i];
          final busy = actingId == b['id'];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(b['status'] ?? ''),
                const SizedBox(height: 8),
                Text(b['package']?['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                Text('العميل: ${b['user']?['fullName']} — ${b['user']?['phone'] ?? ''}', style: const TextStyle(color: ManaratTheme.mute)),
                Text('${b['pilgrimsCount']} أشخاص • ${b['totalPrice']} ر.س'),
                if (busy) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator()),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(onPressed: busy ? null : () => _act(() => _status(b['id'], 'ACCEPTED'), b['id']), child: const Text('قبول', style: TextStyle(color: Colors.white))),
                    OutlinedButton(onPressed: busy ? null : () => _act(() => _status(b['id'], 'REJECTED'), b['id']), child: const Text('رفض')),
                    OutlinedButton(onPressed: busy ? null : () => _act(() => _status(b['id'], 'CONFIRMED'), b['id']), child: const Text('تأكيد')),
                    OutlinedButton(onPressed: busy ? null : () => _act(() => _invoice(b['id']), b['id']), child: const Text('فاتورة')),
                    OutlinedButton(onPressed: busy ? null : () => _act(() => _notify(b), b['id']), child: const Text('إشعار')),
                    if ('${b['user']?['id'] ?? b['userId'] ?? ''}'.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ThreadScreen(
                              otherUserId: '${b['user']?['id'] ?? b['userId']}',
                              title: '${b['user']?['fullName'] ?? 'العميل'}',
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline, size: 16),
                        label: const Text('رد للعميل'),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _act(Future<void> Function() job, String id) async {
    setState(() => actingId = id);
    try {
      await job();
      await load();
    } finally {
      if (mounted) setState(() => actingId = null);
    }
  }

  Future<void> _status(String id, String status) async {
    await ApiClient.instance.dio.patch('/bookings/$id/status', data: {
      'status': status,
      if (status == 'REJECTED') 'rejectionReason': 'تعذر تلبية الطلب حالياً',
    });
  }

  Future<void> _invoice(String id) async {
    await ApiClient.instance.dio.post('/bookings/$id/invoice');
  }

  Future<void> _notify(dynamic b) async {
    await ApiClient.instance.dio.post('/notifications/send', data: {
      'userId': b['userId'] ?? b['user']?['id'],
      'title': 'رسالة من المكتب',
      'body': 'تم تحديث إجراءات حجزك لباقة ${b['package']?['title']}',
    });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال الإشعار')));
  }
}
