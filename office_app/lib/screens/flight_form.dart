import 'package:flutter/material.dart';
import '../core/api.dart';
import '../widgets/ui.dart';

class FlightForm extends StatefulWidget {
  const FlightForm({super.key, this.existing});
  final Map<String, dynamic>? existing;
  @override
  State<FlightForm> createState() => _FlightFormState();
}

class _FlightFormState extends State<FlightForm> {
  late final airline = TextEditingController(text: widget.existing?['airline'] ?? 'الخطوط السعودية');
  late final number = TextEditingController(text: widget.existing?['flightNumber'] ?? 'SV100');
  late final from = TextEditingController(text: widget.existing?['departureAirport'] ?? 'RUH');
  late final to = TextEditingController(text: widget.existing?['arrivalAirport'] ?? 'JED');
  late final dep = TextEditingController(text: '${widget.existing?['departureTime'] ?? '2026-05-10T08:00:00.000Z'}');
  late final arr = TextEditingController(text: '${widget.existing?['arrivalTime'] ?? '2026-05-10T10:00:00.000Z'}');
  late final price = TextEditingController(text: '${widget.existing?['price'] ?? 500}');
  late final seats = TextEditingController(text: '${widget.existing?['availableSeats'] ?? 100}');
  String flightClass = 'ECONOMY';

  bool saving = false;

  @override
  void initState() {
    super.initState();
    flightClass = widget.existing?['flightClass'] ?? 'ECONOMY';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'إضافة رحلة' : 'تعديل الرحلة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: airline, decoration: const InputDecoration(labelText: 'شركة الطيران')),
          const SizedBox(height: 8),
          TextField(controller: number, decoration: const InputDecoration(labelText: 'رقم الرحلة')),
          const SizedBox(height: 8),
          TextField(controller: from, decoration: const InputDecoration(labelText: 'مطار الإقلاع')),
          const SizedBox(height: 8),
          TextField(controller: to, decoration: const InputDecoration(labelText: 'مطار الوصول')),
          const SizedBox(height: 8),
          TextField(controller: dep, decoration: const InputDecoration(labelText: 'وقت الإقلاع ISO')),
          const SizedBox(height: 8),
          TextField(controller: arr, decoration: const InputDecoration(labelText: 'وقت الوصول ISO')),
          const SizedBox(height: 8),
          TextField(controller: price, decoration: const InputDecoration(labelText: 'السعر')),
          const SizedBox(height: 8),
          TextField(controller: seats, decoration: const InputDecoration(labelText: 'المقاعد المتاحة')),
          const SizedBox(height: 8),
          DropdownButton<String>(
            isExpanded: true,
            value: flightClass,
            items: const [
              DropdownMenuItem(value: 'ECONOMY', child: Text('سياحية')),
              DropdownMenuItem(value: 'BUSINESS', child: Text('رجال أعمال')),
            ],
            onChanged: (v) => setState(() => flightClass = v ?? 'ECONOMY'),
          ),
          const SizedBox(height: 12),
          BusyButton(label: 'حفظ الرحلة', busy: saving, onPressed: _save),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final data = {
        'airline': airline.text,
        'flightNumber': number.text,
        'departureAirport': from.text,
        'arrivalAirport': to.text,
        'departureTime': dep.text,
        'arrivalTime': arr.text,
        'price': num.tryParse(price.text) ?? 0,
        'availableSeats': int.tryParse(seats.text) ?? 0,
        'flightClass': flightClass,
      };
      if (widget.existing == null) {
        await ApiClient.instance.dio.post('/flights', data: data);
      } else {
        await ApiClient.instance.dio.patch('/flights/${widget.existing!['id']}', data: data);
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
