import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'thread_screen.dart';

class BookingDetails extends StatefulWidget {
  const BookingDetails({super.key, required this.id});
  final String id;
  @override
  State<BookingDetails> createState() => _BookingDetailsState();
}

class _BookingDetailsState extends State<BookingDetails> {
  Map<String, dynamic>? b;
  bool loading = true;
  bool acting = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/bookings/${widget.id}');
      setState(() => b = Map<String, dynamic>.from(res.data));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: FullLoader(message: 'جاري تحميل الحجز...'));
    if (b == null) return const Scaffold(body: EmptyView(title: 'الحجز غير موجود'));
    final docs = (b!['documents'] as List?) ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الحجز')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatusChip(b!['status'] ?? ''),
          const SizedBox(height: 10),
          Text(b!['package']?['title'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text('عدد الأشخاص: ${b!['pilgrimsCount']} • الإجمالي ${b!['totalPrice']} ر.س'),
          Text('السفر ${b!['travelDate']} — العودة ${b!['returnDate']}', style: const TextStyle(color: ManaratTheme.mute)),
          if (b!['invoiceNumber'] != null) Text('رقم الفاتورة: ${b!['invoiceNumber']}', style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if ('${b!['office']?['ownerId'] ?? ''}'.isNotEmpty && '${b!['office']?['ownerId']}' != 'null')
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ThreadScreen(
                    otherUserId: '${b!['office']['ownerId']}',
                    title: '${b!['office']?['name'] ?? 'المكتب'}',
                  ),
                ),
              ),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('راسل المكتب'),
            ),
          const SizedBox(height: 18),
          const Text('وثائق الحجز', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          if (docs.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('لا توجد وثائق بعد', style: TextStyle(color: ManaratTheme.mute))),
          ...docs.map((d) => ListTile(
                leading: const Icon(Icons.description_outlined, color: ManaratTheme.forest),
                title: Text(d['name'] ?? ''),
                subtitle: Text(d['type'] ?? ''),
                onTap: () async {
                  final url = Uri.parse('${ApiClient.instance.origin}${d['url']}');
                  if (await canLaunchUrl(url)) launchUrl(url);
                },
              )),
          if (b!['status'] == 'PENDING') ...[
            const SizedBox(height: 12),
            BusyButton(
              label: 'إلغاء الطلب',
              busy: acting,
              onPressed: () async {
                setState(() => acting = true);
                await ApiClient.instance.dio.patch('/bookings/${widget.id}/status', data: {'status': 'CANCELLED'});
                await load();
                if (mounted) setState(() => acting = false);
              },
            ),
          ],
        ],
      ),
    );
  }
}
