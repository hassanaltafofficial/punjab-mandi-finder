// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:punjab_mandi_finder/main.dart';

void main() {
  testWidgets('shows unconfigured API guidance', (WidgetTester tester) async {
    await tester.pumpWidget(const PunjabMandiFinderApp());
    await tester.pump();
    expect(find.text('Punjab Mandi Finder'), findsOneWidget);
    expect(find.text('Add mandi'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });
}
