import 'package:flutter_test/flutter_test.dart';

import 'package:vibestream/main.dart';

void main() {
  testWidgets('App boots and shows VibeStream branding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VibeStreamApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('VibeStream'), findsOneWidget);
  });
}
