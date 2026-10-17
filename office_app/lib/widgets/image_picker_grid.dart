import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/api.dart';
import '../core/theme.dart';
import 'ui.dart';

class ImagePickerGrid extends StatefulWidget {
  const ImagePickerGrid({super.key, required this.images, required this.onChanged});
  final List<String> images;
  final ValueChanged<List<String>> onChanged;
  @override
  State<ImagePickerGrid> createState() => _ImagePickerGridState();
}

class _ImagePickerGridState extends State<ImagePickerGrid> {
  bool uploading = false;

  Future<void> _add() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 82);
    if (picked.isEmpty) return;
    setState(() => uploading = true);
    try {
      final next = [...widget.images];
      for (final x in picked) {
        next.add(await ApiClient.instance.uploadImage(x.path));
      }
      widget.onChanged(next);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر رفع الصورة. تحقق من الخادم والصلاحيات.')));
      }
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('صور المكان / الفندق', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 4),
        const Text('أضف صوراً حقيقية للغرف، الواجهة، والقرب من الحرم.', style: TextStyle(color: ManaratTheme.mute)),
        const SizedBox(height: 10),
        if (uploading) const LinearProgressIndicator(color: ManaratTheme.gold, minHeight: 3),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ...widget.images.asMap().entries.map((e) {
              return Stack(
                children: [
                  SizedBox(
                    width: 108,
                    child: MediaImage(url: e.value, height: 108, radius: 16),
                  ),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: InkWell(
                      onTap: () {
                        final next = [...widget.images]..removeAt(e.key);
                        widget.onChanged(next);
                      },
                      child: const CircleAvatar(radius: 14, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white)),
                    ),
                  ),
                ],
              );
            }),
            InkWell(
              onTap: uploading ? null : _add,
              child: Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ManaratTheme.gold, width: 1.4),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, color: ManaratTheme.forest),
                    SizedBox(height: 6),
                    Text('إضافة صور', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
