import 'package:flutter/material.dart';
import '../core/api.dart';

class ServerHostField extends StatefulWidget {
  const ServerHostField({super.key, this.onSaved});
  final VoidCallback? onSaved;

  @override
  State<ServerHostField> createState() => _ServerHostFieldState();
}

class _ServerHostFieldState extends State<ServerHostField> {
  late final controller = TextEditingController(text: ApiClient.instance.host);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ApiClient.instance.setHost(controller.text);
    controller.text = ApiClient.instance.host;
    widget.onSaved?.call();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم حفظ عنوان الخادم: ${ApiClient.instance.host}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            labelText: 'عنوان الخادم (IP)',
            hintText: '192.168.1.10 أو 192.168.1.10:3000',
            prefixIcon: Icon(Icons.dns_outlined),
            helperText: 'غيّر الـ IP هنا عند تغيّر الشبكة. المنفذ الافتراضي 3000.',
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(label: const Text('هذا الجهاز'), onPressed: () { controller.text = 'localhost:3000'; _save(); }),
            ActionChip(label: const Text('محاكي أندرويد'), onPressed: () { controller.text = '10.0.2.2:3000'; _save(); }),
            FilledButton.tonal(onPressed: _save, child: const Text('حفظ الـ IP')),
          ],
        ),
      ],
    );
  }
}
