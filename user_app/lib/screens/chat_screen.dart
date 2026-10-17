import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final messages = <Map<String, String>>[
    {'role': 'bot', 'text': 'السلام عليكم، أنا مساعد منارة. أسأل عن الإحرام أو الجمرات أو الأركان وسأجيب من دليل المنصة المعتمد.'},
  ];
  bool busy = false;
  final suggestions = [
    'كيف أبدأ الإحرام؟',
    'ما هي محظورات الإحرام؟',
    'كيف يتم رمي الجمرات؟',
    'ما هي أركان الحج؟',
    'ماذا أفعل إذا نسيت واجباً من واجبات الحج؟',
    'أين تقع المشاعر المقدسة؟',
  ];

  Future<void> ask(String q) async {
    setState(() {
      messages.add({'role': 'user', 'text': q});
      busy = true;
    });
    try {
      final res = await ApiClient.instance.dio.post('/chat/ask', data: {'question': q});
      messages.add({'role': 'bot', 'text': res.data['answer'] ?? ''});
    } catch (_) {
      messages.add({'role': 'bot', 'text': 'تعذر الوصول للمساعد الآن.'});
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المساعد الذكي')),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              children: suggestions
                  .map((s) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(label: Text(s), onPressed: busy ? null : () => ask(s)),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length + (busy ? 1 : 0),
              itemBuilder: (context, i) {
                if (busy && i == messages.length) {
                  return const Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: ManaratTheme.forest)),
                        SizedBox(width: 8),
                        Text('يكتب من الدليل المعتمد...'),
                      ]),
                    ),
                  );
                }
                final m = messages[i];
                final mine = m['role'] == 'user';
                return Align(
                  alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    constraints: const BoxConstraints(maxWidth: 340),
                    decoration: BoxDecoration(
                      color: mine ? ManaratTheme.forest : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(m['text'] ?? '', style: TextStyle(color: mine ? Colors.white : ManaratTheme.ink, height: 1.5)),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Row(
                children: [
                  Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: 'اكتب سؤالك الشرعي...'))),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: busy
                        ? null
                        : () {
                            final q = controller.text.trim();
                            if (q.isEmpty) return;
                            controller.clear();
                            ask(q);
                          },
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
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
