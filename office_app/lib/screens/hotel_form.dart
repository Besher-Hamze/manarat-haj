import 'package:flutter/material.dart';
import '../core/api.dart';
import '../widgets/image_picker_grid.dart';
import '../widgets/ui.dart';

class HotelForm extends StatefulWidget {
  const HotelForm({super.key, this.existing});
  final Map<String, dynamic>? existing;
  @override
  State<HotelForm> createState() => _HotelFormState();
}

class _HotelFormState extends State<HotelForm> {
  late final name = TextEditingController(text: widget.existing?['name'] ?? '');
  late final address = TextEditingController(text: widget.existing?['address'] ?? '');
  late final description = TextEditingController(text: widget.existing?['description'] ?? '');
  late final rooms = TextEditingController(text: '${widget.existing?['roomsCount'] ?? 10}');
  late final available = TextEditingController(text: '${widget.existing?['availableRooms'] ?? 10}');
  late final price = TextEditingController(text: '${widget.existing?['pricePerNight'] ?? 500}');
  late final persons = TextEditingController(text: '${widget.existing?['personsPerRoom'] ?? 2}');
  late final stars = TextEditingController(text: '${widget.existing?['stars'] ?? 4}');
  late final lat = TextEditingController(text: '${widget.existing?['latitude'] ?? 21.4225}');
  late final lng = TextEditingController(text: '${widget.existing?['longitude'] ?? 39.8262}');
  late final dist = TextEditingController(text: '${widget.existing?['distanceToHaramMeters'] ?? 400}');
  late final amenities = TextEditingController(text: ((widget.existing?['amenities'] as List?) ?? ['واي فاي']).join('، '));
  String city = 'MAKKAH';
  String kind = 'HOTEL';
  List<String> images = [];
  bool saving = false;

  @override
  void initState() {
    super.initState();
    city = widget.existing?['city'] ?? 'MAKKAH';
    kind = widget.existing?['kind'] ?? 'HOTEL';
    images = ((widget.existing?['images'] as List?) ?? []).map((e) => '$e').toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'إضافة مكان' : 'تعديل ${placeKindAr(kind)}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ImagePickerGrid(images: images, onChanged: (v) => setState(() => images = v)),
          const SizedBox(height: 16),
          TextField(controller: name, decoration: InputDecoration(labelText: 'اسم ${placeKindAr(kind)}')),
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerRight, child: Text('نوع المكان', style: TextStyle(fontWeight: FontWeight.w700))),
          DropdownButton<String>(
            isExpanded: true,
            value: kind,
            items: const [
              DropdownMenuItem(value: 'HOTEL', child: Text('فندق')),
              DropdownMenuItem(value: 'RESTAURANT', child: Text('مطعم')),
              DropdownMenuItem(value: 'TRANSPORT', child: Text('نقل / حافلات')),
              DropdownMenuItem(value: 'CAMP', child: Text('مخيم')),
              DropdownMenuItem(value: 'SHOP', child: Text('تسوق')),
              DropdownMenuItem(value: 'OTHER', child: Text('مكان آخر')),
            ],
            onChanged: (v) => setState(() => kind = v ?? 'HOTEL'),
          ),
          const SizedBox(height: 8),
          DropdownButton<String>(
            isExpanded: true,
            value: city,
            items: const [
              DropdownMenuItem(value: 'MAKKAH', child: Text('مكة')),
              DropdownMenuItem(value: 'MADINAH', child: Text('المدينة')),
              DropdownMenuItem(value: 'JEDDAH', child: Text('جدة')),
              DropdownMenuItem(value: 'OTHER', child: Text('أخرى')),
            ],
            onChanged: (v) => setState(() => city = v ?? 'MAKKAH'),
          ),
          const SizedBox(height: 8),
          TextField(controller: address, decoration: const InputDecoration(labelText: 'العنوان')),
          const SizedBox(height: 8),
          TextField(controller: description, maxLines: 3, decoration: const InputDecoration(labelText: 'الوصف')),
          const SizedBox(height: 8),
          TextField(controller: stars, decoration: const InputDecoration(labelText: 'التقييم (نجوم)')),
          const SizedBox(height: 8),
          if (kind == 'HOTEL') ...[
            TextField(controller: rooms, decoration: const InputDecoration(labelText: 'عدد الغرف')),
            const SizedBox(height: 8),
            TextField(controller: available, decoration: const InputDecoration(labelText: 'الغرف المتاحة')),
            const SizedBox(height: 8),
            TextField(controller: price, decoration: const InputDecoration(labelText: 'سعر الليلة')),
            const SizedBox(height: 8),
            TextField(controller: persons, decoration: const InputDecoration(labelText: 'عدد الأشخاص لكل غرفة')),
            const SizedBox(height: 8),
          ] else if (kind == 'RESTAURANT') ...[
            TextField(controller: price, decoration: const InputDecoration(labelText: 'متوسط سعر الوجبة')),
            const SizedBox(height: 8),
          ],
          TextField(controller: lat, decoration: const InputDecoration(labelText: 'خط العرض')),
          const SizedBox(height: 8),
          TextField(controller: lng, decoration: const InputDecoration(labelText: 'خط الطول')),
          const SizedBox(height: 8),
          TextField(controller: dist, decoration: const InputDecoration(labelText: 'المسافة عن الحرم بالمتر')),
          const SizedBox(height: 8),
          TextField(controller: amenities, decoration: const InputDecoration(labelText: 'المرافق (،)')),
          const SizedBox(height: 16),
          BusyButton(label: 'حفظ مع الصور', busy: saving, icon: Icons.save_rounded, onPressed: _save),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final data = {
        'name': name.text,
        'kind': kind,
        'city': city,
        'address': address.text,
        'description': description.text,
        'stars': int.tryParse(stars.text) ?? 3,
        'roomsCount': int.tryParse(rooms.text) ?? 0,
        'availableRooms': int.tryParse(available.text) ?? 0,
        'pricePerNight': num.tryParse(price.text) ?? 0,
        'personsPerRoom': int.tryParse(persons.text) ?? 2,
        'latitude': num.tryParse(lat.text),
        'longitude': num.tryParse(lng.text),
        'distanceToHaramMeters': int.tryParse(dist.text),
        'amenities': amenities.text.split('،').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'images': images,
      };
      if (widget.existing == null) {
        await ApiClient.instance.dio.post('/hotels', data: data);
      } else {
        await ApiClient.instance.dio.patch('/hotels/${widget.existing!['id']}', data: data);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر الحفظ')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
