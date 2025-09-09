// test/widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sih_dashboard/main.dart'; // Make sure this points to your main.dart file

void main() {
  testWidgets('Renders the main dashboard and finds the AppBar title', (
    WidgetTester tester,
  ) async {
    // The test needs to load the .env file just like the real app.
    await dotenv.load(fileName: ".env");

    // Build our app and trigger a frame.
    // We are testing MaydayApp now, not MyApp.
    await tester.pumpWidget(const MyApp());

    // Verify that the AppBar title is correct.
    // This is a much more useful test for your app than the old counter test.
    expect(find.text('MAYDAY Dashboard'), findsOneWidget);

    // We can also verify that the bottom navigation bar items are present.
    expect(find.byIcon(Icons.dashboard), findsOneWidget);
    expect(find.byIcon(Icons.map_sharp), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });
}
