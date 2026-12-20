import 'package:flutter_test/flutter_test.dart';
import 'package:golge_imparatorluk/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GolgeImparatorlukApp());
    expect(find.text('100.000,00 TL'), findsOneWidget);
  });
}