import 'package:flutter_test/flutter_test.dart';
import 'package:manarat_user/main.dart';

void main() {
  testWidgets('app builds', (tester) async {
    await tester.pumpWidget(const ManaratUserApp());
    await tester.pump();
    expect(find.textContaining('منارة'), findsWidgets);
  });
}
