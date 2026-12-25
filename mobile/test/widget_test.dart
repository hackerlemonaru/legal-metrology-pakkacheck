import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legal_metrology_auditor/app/app.dart';
import 'package:legal_metrology_auditor/widgets/status_badge.dart';

void main() {
  testWidgets('Login page renders with Official Officer Sign In header', (WidgetTester tester) async {
    await tester.pumpWidget(const LegalMetrologyAuditorApp());
    // App now opens at LOGIN (SEVA UX fix — permissions requested after login)
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('GOVERNMENT OF INDIA'), findsOneWidget);
    expect(find.text('Legal Metrology Auditor'), findsOneWidget);
    expect(find.text('OFFICIAL OFFICER SIGN IN'), findsOneWidget);
    expect(find.text('OFFICIAL SIGN IN'), findsOneWidget);
  });

  testWidgets('StatusBadge displays PASS and FAIL correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              StatusBadge(
                label: 'PASS',
                backgroundColor: Colors.green,
                textColor: Colors.white,
              ),
              StatusBadge(
                label: 'FAIL',
                backgroundColor: Colors.red,
                textColor: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('PASS'), findsOneWidget);
    expect(find.text('FAIL'), findsOneWidget);
  });
}
