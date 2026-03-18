// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:little_monsters/main.dart';

void main() {
  testWidgets('Top screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LittleMonstersApp());

    // Verify that our title exists.
    expect(find.text('プロンプトマスター'), findsOneWidget);
    expect(find.text('ソロモード'), findsOneWidget);
    expect(find.text('ルール'), findsOneWidget);

    // Verify that non-existent text is not found.
    expect(find.text('0'), findsNothing);
  });
}
