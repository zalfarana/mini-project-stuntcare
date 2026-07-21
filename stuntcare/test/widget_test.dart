import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stuntcare/main.dart';

void main() {
  testWidgets('StuntCare app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StuntCareApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
