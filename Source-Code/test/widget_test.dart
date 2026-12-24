import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/app/colorsense_app.dart';

void main() {
  testWidgets('ColorSense app shows four bottom navigation destinations',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ColorSenseApp());
    await tester.pump();

    expect(find.text('ColorSense'), findsOneWidget);
    expect(find.text('Feel'), findsOneWidget);
    expect(find.text('Stories'), findsOneWidget);
    expect(find.text('Calm'), findsOneWidget);
    expect(find.text('Parent'), findsOneWidget);

    await tester.tap(find.text('Parent'));
    await tester.pump();
    expect(find.text('Parent'), findsWidgets);
  });
}
