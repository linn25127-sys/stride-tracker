import 'package:flutter_test/flutter_test.dart';
import 'package:stride_app/main.dart';

void main() {
  testWidgets('STRIDE app launches splash animation cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StrideApp());
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('%'), findsOneWidget);
  });
}
