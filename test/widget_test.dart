// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:gsheets2md/main.dart';

void main() {
  testWidgets('render converter page', (WidgetTester tester) async {
    await tester.pumpWidget(const Gsheets2MdApp());

    expect(find.text('Google 表格转 Markdown'), findsOneWidget);
    expect(find.text('转换'), findsOneWidget);
    expect(find.text('复制结果'), findsOneWidget);
  });
}
