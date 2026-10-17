import 'package:flutter_test/flutter_test.dart';
import 'package:manarat_office/main.dart';

void main() {
  testWidgets('office app builds', (tester) async {
    await tester.pumpWidget(const OfficeApp());
    await tester.pump();
    expect(find.textContaining('المكاتب'), findsWidgets);
  });
}
