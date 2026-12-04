import 'package:flutter_test/flutter_test.dart';
import 'package:walkly_app/main.dart';

void main() {
  testWidgets('Walkly launches into 3-step onboarding cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WalklyApp());
    await tester.pumpAndSettle();
    expect(find.text('Tell us about you'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
  });
}
