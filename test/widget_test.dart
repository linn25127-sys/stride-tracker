import 'package:flutter_test/flutter_test.dart';
import 'package:stride_tracker/main.dart';

void main() {
  testWidgets('Footstep tracker dashboard renders all key sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StrideTrackerApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Good Evening, Alex!'), findsOneWidget);
    expect(find.text('420'), findsOneWidget);
    expect(find.text('6.1'), findsOneWidget);
    expect(find.text('52'), findsOneWidget);
    expect(find.text('Weekly Progress'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Trends'), findsOneWidget);
    expect(find.text('Challenges'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
