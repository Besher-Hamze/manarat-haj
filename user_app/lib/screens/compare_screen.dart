import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, required this.ids});
  final List<String> ids;
  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  List items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    ApiClient.instance.dio.get('/packages/compare', queryParameters: {'ids': widget.ids.join(',')}).then((r) {
      setState(() {
        items = r.data;
        loading = false;
      });
    }).catchError((_) {
      setState(() => loading = false);
      return null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مقارنة الباقات')),
      body: loading
          ? const FullLoader(message: 'جاري تجهيز المقارنة...')
          : items.isEmpty
              ? const EmptyView(title: 'لا توجد بيانات للمقارنة')
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(16),
                  child: DataTable(
                    headingRowColor: const WidgetStatePropertyAll(Color(0xFFD1FAE5)),
                    dataRowColor: const WidgetStatePropertyAll(Colors.white),
                    headingTextStyle: const TextStyle(color: ManaratTheme.forestDark, fontWeight: FontWeight.w900),
                    columns: [
                      const DataColumn(label: Text('البند')),
                      ...items.map((p) => DataColumn(label: Text(p['title'] ?? '', maxLines: 2))),
                    ],
                    rows: [
                      _row('السعر', items.map((p) => '${p['price']} ر.س').toList()),
                      _row('المدة', items.map((p) => '${p['durationDays']} يوم').toList()),
                      _row('النوع', items.map((p) => '${p['type']}').toList()),
                      _row('المكتب', items.map((p) => '${p['office']?['name'] ?? ''}').toList()),
                      _row('السفر', items.map((p) => '${p['startDate']}').toList()),
                      _row('العودة', items.map((p) => '${p['endDate']}').toList()),
                      _row('فنادق', items.map((p) => '${(p['hotels'] as List?)?.length ?? 0}').toList()),
                      _row('رحلات', items.map((p) => '${(p['flights'] as List?)?.length ?? 0}').toList()),
                    ],
                  ),
                ),
    );
  }

  DataRow _row(String label, List<String> values) => DataRow(cells: [
        DataCell(Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
        ...values.map((v) => DataCell(Text(v))),
      ]);
}
