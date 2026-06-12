import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doanappdulich/main.dart';

void main() {
  testWidgets('App builds and shows auth or main screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TravelGuideApp());
    await tester.pump();

    // App shows either loading, login, or main screen
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
