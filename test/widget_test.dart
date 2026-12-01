import 'package:flutter_test/flutter_test.dart';
import 'package:scentbook/main.dart';

void main() {
  testWidgets('ScentBook app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ScentBookApp());

    expect(find.text('ScentBook'), findsOneWidget);
  });
}