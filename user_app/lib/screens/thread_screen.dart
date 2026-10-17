import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'package:provider/provider.dart';

class ThreadScreen extends StatefulWidget {
  const ThreadScreen({super.key, required this.otherUserId, required this.title});
  final String otherUserId;
  final String title;
  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  List items = [];
  bool loading = true;
  bool sending = false;
  final input = TextEditingController();
  final scroll = ScrollController();

  String get me => context.read<Session>().user?['id'] ?? '';

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/messages/thread/${widget.otherUserId}');
      await ApiClient.instance.dio.patch('/messages/thread/${widget.otherUserId}/read');
      setState(() => items = res.data is List ? res.data : []);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() => sending = true);
    try {
      await ApiClient.instance.dio.post('/messages', data: {
        'receiverId': widget.otherUserId,
        'content': text,
      });
      input.clear();
      await load();
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ManaratTheme.cream,
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: loading
                ? const FullLoader(message: 'جاري تحميل المحادثة...')
                : items.isEmpty
                    ? const EmptyView(title: 'ابدأ المحادثة', subtitle: 'اكتب رسالتك وسيصلك الرد هنا', icon: Icons.forum_outlined)
                    : ListView.builder(
                        controller: scroll,
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final m = items[i];
                          final mine = '${m['senderId']}' == me;
                          return Align(
                            alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              constraints: const BoxConstraints(maxWidth: 320),
                              decoration: BoxDecoration(
                                color: mine ? ManaratTheme.forest : Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(18),
                                  topRight: const Radius.circular(18),
                                  bottomLeft: Radius.circular(mine ? 4 : 18),
                                  bottomRight: Radius.circular(mine ? 18 : 4),
                                ),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3))],
                              ),
                              child: Text(
                                '${m['content'] ?? ''}',
                                style: TextStyle(color: mine ? Colors.white : ManaratTheme.ink, height: 1.45, fontWeight: FontWeight.w600),
                              ),
                            ),
                          );
                        },
                      ),
          ),
          SafeArea(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(hintText: 'اكتب رسالتك...'),
                      onSubmitted: (_) => send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: sending ? null : send,
                    style: IconButton.styleFrom(backgroundColor: ManaratTheme.forest, foregroundColor: Colors.white),
                    icon: sending
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
