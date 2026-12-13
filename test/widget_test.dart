import 'package:flutter_test/flutter_test.dart';
import 'package:prvaapk/main.dart';

void main() {
  testWidgets('GradEvent renders home screen in guest mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GradEventApp());
    await tester.pumpAndSettle();

    expect(find.text('Prijava'), findsOneWidget);
    expect(find.textContaining('Predstojeci dogadjaji'), findsOneWidget);
  });
}
