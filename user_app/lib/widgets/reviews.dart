import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api.dart';
import '../core/theme.dart';
import 'ui.dart';

const _gold = Color(0xFFF59E0B);

/// صف نجوم للعرض فقط (يدعم أنصاف النجوم).
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.value, this.size = 16});
  final num value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final n = i + 1;
        final icon = value >= n
            ? Icons.star_rounded
            : value >= n - 0.5
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded;
        return Icon(icon, size: size, color: _gold);
      }),
    );
  }
}

/// شارة صغيرة: ★ 4.5 (12)
class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.average, required this.count, this.light = false});
  final num average;
  final int count;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : ManaratTheme.ink;
    if (count == 0) {
      return Text('لا تقييمات بعد', style: TextStyle(color: light ? Colors.white70 : ManaratTheme.mute, fontSize: 12));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.star_rounded, size: 16, color: _gold),
      const SizedBox(width: 2),
      Text(average.toStringAsFixed(1), style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
      Text(' ($count)', style: TextStyle(color: light ? Colors.white70 : ManaratTheme.mute, fontSize: 12)),
    ]);
  }
}

/// تبويب التقييمات في صفحة المكتب: الملخص، زر التقييم، وقائمة التعليقات.
class OfficeReviewsTab extends StatefulWidget {
  const OfficeReviewsTab({super.key, required this.officeId, this.onChanged});
  final String officeId;
  final VoidCallback? onChanged;

  @override
  State<OfficeReviewsTab> createState() => _OfficeReviewsTabState();
}

class _OfficeReviewsTabState extends State<OfficeReviewsTab> with AutomaticKeepAliveClientMixin {
  Map<String, dynamic>? data;
  Map<String, dynamic>? mine;
  bool loading = true;
  String? error;

  @override
  bool get wantKeepAlive => true;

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
    final api = ApiClient.instance.dio;
    try {
      final res = await api.get('/reviews/office/${widget.officeId}');
      Map<String, dynamic>? me;
      try {
        final m = await api.get('/reviews/office/${widget.officeId}/mine');
        me = Map<String, dynamic>.from(m.data);
      } catch (_) {}
      setState(() {
        data = Map<String, dynamic>.from(res.data);
        mine = me;
      });
    } catch (_) {
      setState(() => error = 'تعذر تحميل التقييمات');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _openSheet() async {
    final existing = mine?['review'] == null ? null : Map<String, dynamic>.from(mine!['review']);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ReviewSheet(officeId: widget.officeId, existing: existing),
    );
    if (saved == true) {
      await load();
      widget.onChanged?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (loading) return const FullLoader(message: 'جاري تحميل التقييمات...');
    if (error != null) return EmptyView(title: error!, icon: Icons.wifi_off_rounded);
    final d = data!;
    final items = (d['items'] as List?) ?? [];
    final count = (d['count'] as num?)?.toInt() ?? 0;
    final avg = (d['average'] as num?) ?? 0;
    final dist = Map<String, dynamic>.from(d['distribution'] ?? {});
    final canReview = mine?['canReview'] == true;
    final hasMine = mine?['review'] != null;

    return RefreshIndicator(
      color: ManaratTheme.forest,
      onRefresh: load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Column(children: [
                Text(count == 0 ? '—' : avg.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
                StarRow(value: avg, size: 18),
                const SizedBox(height: 4),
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
                        SizedBox(width: 14, child: Text('$s', style: const TextStyle(fontSize: 12, color: ManaratTheme.mute))),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: count == 0 ? 0 : n / count,
                              minHeight: 7,
                              backgroundColor: const Color(0xFFF3F4F6),
                              color: _gold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(width: 22, child: Text('$n', textAlign: TextAlign.end, style: const TextStyle(fontSize: 12, color: ManaratTheme.mute))),
                      ]),
                    );
                  }).toList(),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          if (canReview || hasMine)
            FilledButton.icon(
              onPressed: canReview ? _openSheet : null,
              icon: Icon(hasMine ? Icons.edit_outlined : Icons.rate_review_outlined, color: Colors.white),
              label: Text(hasMine ? 'تعديل تقييمي' : 'قيّم المكتب', style: const TextStyle(color: Colors.white)),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(14)),
              child: const Row(children: [
                Icon(Icons.info_outline, color: Color(0xFF92400E), size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text('يمكنك تقييم المكتب بعد أن يقبل حجزك لديه.',
                      style: TextStyle(color: Color(0xFF92400E), fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: EmptyView(title: 'لا تقييمات بعد', subtitle: 'كن أول من يقيّم هذا المكتب', icon: Icons.star_outline_rounded),
            )
          else
            ...items.map((r) => ReviewTile(review: Map<String, dynamic>.from(r), mineId: mine?['review']?['id'])),
        ],
      ),
    );
  }
}

class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review, this.mineId});
  final Map<String, dynamic> review;
  final dynamic mineId;

  @override
  Widget build(BuildContext context) {
    final r = review;
    final name = '${r['userName'] ?? 'حاج'}';
    final comment = '${r['comment'] ?? ''}';
    final reply = '${r['reply'] ?? ''}';
    final date = DateTime.tryParse('${r['createdAt']}');
    final isMine = mineId != null && mineId == r['id'];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: isMine ? Border.all(color: ManaratTheme.forest, width: 1.2) : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFFD1FAE5),
            child: Text(name.isNotEmpty ? name.characters.first : '؟',
                style: const TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isMine ? '$name (أنت)' : name, style: const TextStyle(fontWeight: FontWeight.w800, color: ManaratTheme.ink)),
              if (date != null)
                Text(DateFormat('yyyy/MM/dd').format(date.toLocal()), style: const TextStyle(color: ManaratTheme.mute, fontSize: 11)),
            ]),
          ),
          StarRow(value: (r['rating'] as num?) ?? 0, size: 15),
        ]),
        if (comment.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(comment, style: const TextStyle(color: ManaratTheme.ink, height: 1.5)),
        ],
        if (reply.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.reply_rounded, size: 16, color: ManaratTheme.forest),
                SizedBox(width: 4),
                Text('ردّ المكتب', style: TextStyle(color: ManaratTheme.forest, fontWeight: FontWeight.w900, fontSize: 12)),
              ]),
              const SizedBox(height: 4),
              Text(reply, style: const TextStyle(color: ManaratTheme.ink, fontSize: 13, height: 1.5)),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// نافذة سفلية لإضافة/تعديل/حذف التقييم. تُرجع true عند أي تغيير.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet({super.key, required this.officeId, this.existing});
  final String officeId;
  final Map<String, dynamic>? existing;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  late int rating = (widget.existing?['rating'] as num?)?.toInt() ?? 0;
  late final comment = TextEditingController(text: '${widget.existing?['comment'] ?? ''}');
  bool busy = false;

  static const _labels = {1: 'سيئ', 2: 'مقبول', 3: 'جيد', 4: 'جيد جداً', 5: 'ممتاز'};

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  String _err(Object e) {
    if (e is DioException) {
      final m = e.response?.data is Map ? e.response?.data['message'] : null;
      if (m is String) return m;
      if (m is List && m.isNotEmpty) return '${m.first}';
    }
    return 'تعذر حفظ التقييم';
  }

  Future<void> _save() async {
    if (rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر عدد النجوم أولاً')));
      return;
    }
    setState(() => busy = true);
    try {
      await ApiClient.instance.dio.put('/reviews/office/${widget.officeId}', data: {
        'rating': rating,
        'comment': comment.text.trim(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف التقييم'),
        content: const Text('هل تريد حذف تقييمك لهذا المكتب؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => busy = true);
    try {
      await ApiClient.instance.dio.delete('/reviews/${widget.existing!['id']}');
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.existing == null ? 'قيّم المكتب' : 'تعديل تقييمك',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ManaratTheme.ink)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final n = i + 1;
              return IconButton(
                onPressed: busy ? null : () => setState(() => rating = n),
                iconSize: 40,
                icon: Icon(rating >= n ? Icons.star_rounded : Icons.star_outline_rounded, color: _gold),
              );
            }),
          ),
          Text(_labels[rating] ?? 'اضغط على النجوم للتقييم',
              textAlign: TextAlign.center, style: const TextStyle(color: ManaratTheme.mute, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          TextField(
            controller: comment,
            maxLines: 4,
            maxLength: 1000,
            enabled: !busy,
            decoration: const InputDecoration(
              hintText: 'اكتب تعليقك عن تجربتك مع المكتب (اختياري)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          BusyButton(label: 'حفظ التقييم', icon: Icons.check, busy: busy, onPressed: _save),
          if (widget.existing != null)
            TextButton.icon(
              onPressed: busy ? null : _delete,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text('حذف تقييمي', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
    );
  }
}
