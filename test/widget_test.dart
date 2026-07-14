import 'package:flutter_test/flutter_test.dart';

import 'package:sungodrisegame/main.dart';

void main() {
  testWidgets('App boots and shows the loading label', (tester) async {
    await tester.pumpWidget(const SunGodRiseApp());
    await tester.pump();

    expect(find.textContaining('Loading'), findsOneWidget);
  });
}
