import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/server_host_field.dart';
import '../widgets/ui.dart';
import 'inbox_screen.dart';
import 'map_screen.dart';
import 'notifications_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final name = TextEditingController(text: context.read<Session>().user?['fullName'] ?? '');
  late final phone = TextEditingController(text: context.read<Session>().user?['phone'] ?? '');
  bool saving = false;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [ManaratTheme.forestDark, ManaratTheme.forest]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.account_circle, color: Colors.white, size: 52),
              Text(session.user?['fullName'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              Text(session.user?['email'] ?? '', style: const TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            leading: const Icon(Icons.chat_outlined, color: ManaratTheme.forest),
            title: const Text('رسائلي مع المكاتب'),
            subtitle: const Text('محادثاتك وردود المكاتب'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen())),
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            leading: const Icon(Icons.notifications_outlined, color: ManaratTheme.forest),
            title: const Text('الإشعارات'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            leading: const Icon(Icons.map_outlined, color: ManaratTheme.forest),
            title: const Text('خريطة المشاعر والفنادق'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen())),
          ),
          const SizedBox(height: 16),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
          const SizedBox(height: 10),
          TextField(controller: phone, decoration: const InputDecoration(labelText: 'الجوال')),
          const SizedBox(height: 18),
          const Text('اتصال الخادم', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const ServerHostField(),
          const SizedBox(height: 16),
          BusyButton(
            label: 'حفظ الملف الشخصي',
            busy: saving,
            onPressed: () async {
              setState(() => saving = true);
              await ApiClient.instance.dio.patch('/users/me', data: {'fullName': name.text, 'phone': phone.text});
              await session.boot();
              if (mounted) setState(() => saving = false);
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: session.logout, child: const Text('تسجيل الخروج')),
        ],
      ),
    );
  }
}
