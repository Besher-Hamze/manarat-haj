import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'thread_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});
  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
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
      final res = await ApiClient.instance.dio.get('/messages/conversations');
      setState(() => items = res.data is List ? res.data : []);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ManaratTheme.cream,
      appBar: AppBar(title: const Text('رسائلي مع المكاتب')),
      body: loading
          ? const FullLoader(message: 'جاري تحميل الرسائل...')
          : items.isEmpty
              ? const EmptyView(title: 'لا رسائل بعد', subtitle: 'افتح أي باقة واضغط «راسل المكتب»', icon: Icons.chat_outlined)
              : RefreshIndicator(
                  onRefresh: load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final c = items[i];
                      final name = '${c['officeName'] ?? c['user']?['fullName'] ?? 'محادثة'}';
                      final unread = int.tryParse('${c['unread'] ?? 0}') ?? 0;
                      final initial = name.isNotEmpty ? name.substring(0, 1) : 'م';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: ManaratTheme.forest,
                            foregroundColor: Colors.white,
                            child: Text(initial, style: const TextStyle(fontWeight: FontWeight.w900)),
                          ),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                          subtitle: Text('${c['lastMessage'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: ManaratTheme.mute)),
                          trailing: unread > 0
                              ? CircleAvatar(
                                  radius: 12,
                                  backgroundColor: ManaratTheme.forest,
                                  child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                                )
                              : const Icon(Icons.chevron_left, color: ManaratTheme.mute),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ThreadScreen(otherUserId: '${c['otherUserId']}', title: name),
                            ),
                          ).then((_) => load()),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
