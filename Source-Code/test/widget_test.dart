import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/app/colorsense_app.dart';

void main() {
  testWidgets('ColorSense app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const ColorSenseApp());
    expect(find.text('ColorSense'), findsOneWidget);
  });
}
