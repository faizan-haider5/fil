import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finalapp/main.dart';

void main() {
  testWidgets('Academy login portal loads successfully', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('THE EXCELLENT SCIENCE ACADEMY CHINIOT'), findsOneWidget);
    expect(find.text('Academy Management Portal'), findsOneWidget);
    expect(find.text('LOG IN'), findsOneWidget);
  });

  testWidgets('Teacher Portal loads dashboard successfully', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'is_authenticated': true,
      'user_role': 'teacher',
      'user_id': 'teacher-sajid',
      'user_name': 'Sajid Ali',
      'user_mobile': '03001234567',
    });

    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Verify it loads teacher dashboard without hanging on loading
    expect(find.text('Welcome, Sajid Ali'), findsOneWidget);
  });
}
