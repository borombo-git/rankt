import 'package:flutter_test/flutter_test.dart';
import 'package:rankt/app.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(RanktApp());
    expect(find.text('Rankt'), findsOneWidget);
  });
}
