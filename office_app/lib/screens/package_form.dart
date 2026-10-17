import 'package:flutter/material.dart';
import '../core/api.dart';
import '../widgets/image_picker_grid.dart';
import '../widgets/ui.dart';

class PackageForm extends StatefulWidget {
  const PackageForm({super.key, this.existing});
  final Map<String, dynamic>? existing;
  @override
  State<PackageForm> createState() => _PackageFormState();
}

class _PackageFormState extends State<PackageForm> {
  late final title = TextEditingController(text: widget.existing?['title'] ?? '');
  late final description = TextEditingController(text: widget.existing?['description'] ?? '');
  late final price = TextEditingController(text: '${widget.existing?['price'] ?? ''}');
  late final days = TextEditingController(text: '${widget.existing?['durationDays'] ?? '7'}');
  late final slots = TextEditingController(text: '${widget.existing?['availableSlots'] ?? '20'}');
  late final start = TextEditingController(text: '${widget.existing?['startDate'] ?? '2026-06-01'}');
  late final end = TextEditingController(text: '${widget.existing?['endDate'] ?? '2026-06-10'}');
  late final includes = TextEditingController(text: ((widget.existing?['includes'] as List?) ?? []).join('، '));
  String type = 'UMRAH';
  String status = 'PUBLISHED';
  List hotels = [];
  List flights = [];
  final hotelIds = <String>{};
  final flightIds = <String>{};
  List<String> images = [];
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    type = widget.existing?['type'] ?? 'UMRAH';
    status = widget.existing?['status'] ?? 'PUBLISHED';
    images = ((widget.existing?['images'] as List?) ?? []).map((e) => '$e').toList();
    for (final h in (widget.existing?['hotels'] as List?) ?? []) {
      hotelIds.add(h['id']);
    }
    for (final f in (widget.existing?['flights'] as List?) ?? []) {
      flightIds.add(f['id']);
    }
    _loadLinks();
  }

  Future<void> _loadLinks() async {
    try {
      final h = await ApiClient.instance.dio.get('/hotels/mine');
      final f = await ApiClient.instance.dio.get('/flights/mine');
      setState(() {
        hotels = h.data;
        flights = f.data;
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'باقة جديدة' : 'تعديل الباقة')),
      body: loading
          ? const FullLoader(message: 'جاري تحميل الفنادق والرحلات...')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ImagePickerGrid(images: images, onChanged: (v) => setState(() => images = v)),
                const SizedBox(height: 14),
                TextField(controller: title, decoration: const InputDecoration(labelText: 'العنوان')),
                const SizedBox(height: 8),
                TextField(controller: description, maxLines: 3, decoration: const InputDecoration(labelText: 'الوصف')),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  value: type,
                  items: const [DropdownMenuItem(value: 'UMRAH', child: Text('عمرة')), DropdownMenuItem(value: 'HAJJ', child: Text('حج'))],
                  onChanged: (v) => setState(() => type = v ?? 'UMRAH'),
                ),
                const SizedBox(height: 8),
                TextField(controller: price, decoration: const InputDecoration(labelText: 'السعر'), keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                TextField(controller: days, decoration: const InputDecoration(labelText: 'المدة بالأيام')),
                const SizedBox(height: 8),
                TextField(controller: slots, decoration: const InputDecoration(labelText: 'المقاعد المتاحة')),
                const SizedBox(height: 8),
                TextField(controller: start, decoration: const InputDecoration(labelText: 'تاريخ البداية YYYY-MM-DD')),
                const SizedBox(height: 8),
                TextField(controller: end, decoration: const InputDecoration(labelText: 'تاريخ النهاية')),
                const SizedBox(height: 8),
                TextField(controller: includes, decoration: const InputDecoration(labelText: 'يشمل (افصل بـ ،)')),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  value: status,
                  items: const [
                    DropdownMenuItem(value: 'DRAFT', child: Text('مسودة')),
                    DropdownMenuItem(value: 'PUBLISHED', child: Text('منشورة')),
                    DropdownMenuItem(value: 'ARCHIVED', child: Text('مؤرشفة')),
                  ],
                  onChanged: (v) => setState(() => status = v ?? 'PUBLISHED'),
                ),
                const SizedBox(height: 12),
                const Text('ربط الفنادق', style: TextStyle(fontWeight: FontWeight.w900)),
                ...hotels.map((h) => CheckboxListTile(
                      value: hotelIds.contains(h['id']),
                      title: Text(h['name'] ?? ''),
                      secondary: SizedBox(width: 48, child: MediaImage(url: coverOf(Map<String, dynamic>.from(h)), height: 48, radius: 10)),
                      onChanged: (v) => setState(() => v == true ? hotelIds.add(h['id']) : hotelIds.remove(h['id'])),
                    )),
                const Text('ربط الرحلات', style: TextStyle(fontWeight: FontWeight.w900)),
                ...flights.map((f) => CheckboxListTile(
                      value: flightIds.contains(f['id']),
                      title: Text('${f['airline']} ${f['flightNumber']}'),
                      onChanged: (v) => setState(() => v == true ? flightIds.add(f['id']) : flightIds.remove(f['id'])),
                    )),
                BusyButton(label: 'حفظ الباقة', busy: saving, onPressed: _save),
              ],
            ),
    );
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final data = {
        'title': title.text,
        'description': description.text,
        'type': type,
        'price': num.tryParse(price.text) ?? 0,
        'durationDays': int.tryParse(days.text) ?? 1,
        'availableSlots': int.tryParse(slots.text) ?? 0,
        'startDate': start.text,
        'endDate': end.text,
        'includes': includes.text.split('،').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'status': status,
        'hotelIds': hotelIds.toList(),
        'flightIds': flightIds.toList(),
        'images': images,
      };
      if (widget.existing == null) {
        await ApiClient.instance.dio.post('/packages', data: data);
      } else {
        await ApiClient.instance.dio.patch('/packages/${widget.existing!['id']}', data: data);
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
