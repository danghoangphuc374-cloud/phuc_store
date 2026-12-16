import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Kiểm tra Flutter có thể hiển thị giao diện', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('PHUC STORE'),
        ),
      ),
    );

    expect(find.text('PHUC STORE'), findsOneWidget);
  });
}