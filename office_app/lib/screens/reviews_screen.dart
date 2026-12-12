import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';

const _star = Color(0xFFF59E0B);

/// تقييمات المكتب: الملخص وقائمة التعليقات مع إمكانية الرد.
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});
  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  Map<String, dynamic>? data;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/reviews/my-office');
      setState(() => data = Map<String, dynamic>.from(res.data));
    } catch (_) {
      setState(() => error = 'تعذر تحميل التقييمات');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _reply(Map<String, dynamic> r) async {
    final ctrl = TextEditingController(text: '${r['reply'] ?? ''}');
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(c).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('الرد على ${r['userName'] ?? 'الحاج'}',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            maxLines: 4,
            maxLength: 1000,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'اكتب ردّك (اتركه فارغاً لحذف الرد)', border: OutlineInputBorder()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, ctrl.text.trim()),
            child: const Text('حفظ الرد', style: TextStyle(color: Colors.white)),
          ),
        ]),
      ),
    );
    ctrl.dispose();
    if (text == null) return;
    try {
      await ApiClient.instance.dio.patch('/reviews/${r['id']}/reply', data: {'reply': text});
      await load();
    } catch (e) {
      final msg = e is DioException && e.response?.data is Map ? '${e.response?.data['message']}' : 'تعذر حفظ الرد';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Widget _stars(num v, {double size = 16}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          final n = i + 1;
          return Icon(
            v >= n ? Icons.star_rounded : (v >= n - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
            size: size,
            color: _star,
          );
        }),
      );

  @override
  Widget build(BuildContext context) {
    if (loading) return const FullLoader(message: 'جاري تحميل التقييمات...');
    if (error != null) return EmptyView(title: error!, icon: Icons.wifi_off_rounded);
    final d = data!;
    final items = (d['items'] as List?) ?? [];
    final count = (d['count'] as num?)?.toInt() ?? 0;
    final avg = (d['average'] as num?) ?? 0;
    final dist = Map<String, dynamic>.from(d['distribution'] ?? {});

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Column(children: [
                  Text(count == 0 ? '—' : avg.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                  _stars(avg, size: 18),
                  Text('$count تقييم', style: const TextStyle(color: ManaratTheme.mute, fontSize: 12)),
                ]),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [5, 4, 3, 2, 1].map((s) {
                      final n = (dist['$s'] as num?)?.toInt() ?? 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(children: [
                          SizedBox(width: 14, child: Text('$s', style: const TextStyle(fontSize: 12))),
                          const SizedBox(width: 6),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: count == 0 ? 0 : n / count,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(99),
                              backgroundColor: ManaratTheme.line,
                              color: _star,
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(width: 22, child: Text('$n', textAlign: TextAlign.end, style: const TextStyle(fontSize: 12))),
                        ]),
                      );
                    }).toList(),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: EmptyView(
                title: 'لا تقييمات بعد',
                subtitle: 'يستطيع الحجاج تقييم مكتبك بعد قبول حجوزاتهم',
                icon: Icons.star_outline_rounded,
              ),
            )
          else
            ...items.map((raw) {
              final r = Map<String, dynamic>.from(raw);
              final comment = '${r['comment'] ?? ''}';
              final reply = '${r['reply'] ?? ''}';
              final date = DateTime.tryParse('${r['createdAt']}');
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${r['userName'] ?? 'حاج'}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          if (date != null)
                            Text(DateFormat('yyyy/MM/dd').format(date.toLocal()),
                                style: const TextStyle(color: ManaratTheme.mute, fontSize: 11)),
                        ]),
                      ),
                      _stars((r['rating'] as num?) ?? 0),
                    ]),
                    if (comment.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(comment, style: const TextStyle(height: 1.5)),
                    ],
                    if (reply.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12)),
                        child: Text('ردّك: $reply', style: const TextStyle(fontSize: 13, height: 1.5)),
                      ),
                    ],
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () => _reply(r),
                        icon: Icon(reply.isEmpty ? Icons.reply_rounded : Icons.edit_outlined, size: 18),
                        label: Text(reply.isEmpty ? 'ردّ' : 'تعديل الرد'),
                      ),
                    ),
                  ]),
                ),
              );
            }),
        ],
      ),
    );
  }
}
