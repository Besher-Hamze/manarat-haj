import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'thread_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});
  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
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
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          color: Colors.white,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الرد على العملاء', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: ManaratTheme.ink)),
              Text('محادثات الحجاج والمعتمرين مع مكتبك', style: TextStyle(color: ManaratTheme.mute)),
            ],
          ),
        ),
        Expanded(
          child: loading
              ? const FullLoader(message: 'جاري تحميل محادثات العملاء...')
              : items.isEmpty
                  ? const EmptyView(
                      title: 'لا رسائل من العملاء بعد',
                      subtitle: 'عندما يراسلك عميل من صفحة الباقة تظهر المحادثة هنا للرد',
                      icon: Icons.support_agent_outlined,
                    )
                  : RefreshIndicator(
                      onRefresh: load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final c = items[i];
                          final name = '${c['user']?['fullName'] ?? c['officeName'] ?? 'عميل'}';
                          final unread = int.tryParse('${c['unread'] ?? 0}') ?? 0;
                          final initial = name.isNotEmpty ? name.substring(0, 1) : 'ع';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFD1FAE5),
                                foregroundColor: ManaratTheme.forest,
                                child: Text(initial, style: const TextStyle(fontWeight: FontWeight.w900)),
                              ),
                              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                              subtitle: Text('${c['lastMessage'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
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
        ),
      ],
    );
  }
}
