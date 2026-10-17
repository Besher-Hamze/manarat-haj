import 'package:flutter/material.dart';
import '../core/api.dart';
import '../widgets/ui.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/notifications');
      setState(() => items = res.data);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          TextButton(
            onPressed: () async {
              await ApiClient.instance.dio.patch('/notifications/read-all');
              load();
            },
            child: const Text('قراءة الكل', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: loading
          ? const FullLoader(message: 'جاري تحميل الإشعارات...')
          : items.isEmpty
              ? const EmptyView(title: 'لا إشعارات', icon: Icons.notifications_none)
              : RefreshIndicator(
                  onRefresh: load,
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final n = items[i];
                      return ListTile(
                        leading: Icon(n['read'] == true ? Icons.notifications_none : Icons.notifications_active),
                        title: Text(n['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(n['body'] ?? ''),
                        onTap: () async {
                          await ApiClient.instance.dio.patch('/notifications/${n['id']}/read');
                          load();
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
