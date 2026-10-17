import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';

class BookingForm extends StatefulWidget {
  const BookingForm({super.key, required this.package});
  final Map<String, dynamic> package;
  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  int count = 1;
  final notes = TextEditingController();
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final total = (double.tryParse('${widget.package['price']}') ?? 0) * count;
    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد طلب الحجز')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MediaImage(url: coverOf(widget.package), height: 160),
          const SizedBox(height: 14),
          Text(widget.package['title'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text('سفر: ${widget.package['startDate']} — عودة: ${widget.package['endDate']}', style: const TextStyle(color: ManaratTheme.mute)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Row(
              children: [
                const Text('عدد الأشخاص', style: TextStyle(fontWeight: FontWeight.w800)),
                const Spacer(),
                IconButton.filledTonal(onPressed: () => setState(() => count = count > 1 ? count - 1 : 1), icon: const Icon(Icons.remove)),
                Text('$count', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                IconButton.filledTonal(onPressed: () => setState(() => count++), icon: const Icon(Icons.add)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(controller: notes, maxLines: 3, decoration: const InputDecoration(labelText: 'ملاحظات للمكتب')),
          const SizedBox(height: 16),
          Text('الإجمالي المتوقع: $total ر.س', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: ManaratTheme.forest)),
          const SizedBox(height: 20),
          BusyButton(label: 'إرسال طلب الحجز', busy: busy, icon: Icons.send_rounded, onPressed: _send),
        ],
      ),
    );
  }

  Future<void> _send() async {
    setState(() => busy = true);
    try {
      await ApiClient.instance.dio.post('/bookings', data: {
        'packageId': widget.package['id'],
        'pilgrimsCount': count,
        'notes': notes.text,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال الطلب للمكتب')));
        Navigator.popUntil(context, (r) => r.isFirst);
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الطلب')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
