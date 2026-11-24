import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_rehab/rehab_theme.dart';

void main() {
  testWidgets('Smart Rehab theme loads', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: RehabTheme.build(),
      home: const Scaffold(body: Center(child: Text('Smart Rehab'))),
    ));
    expect(find.text('Smart Rehab'), findsOneWidget);
  });
}
