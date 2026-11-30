import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl_mobile_field/intl_mobile_field.dart';

/// Edit Profile seeds the phone field with `+62…` (PRD-021): the field must
/// pick Indonesia and keep only the national number. A bare national number
/// made it fall back to Afghanistan (+93).
void main() {
  Future<TextEditingController> pump(WidgetTester tester, String text) async {
    final controller = TextEditingController(text: text);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IntlMobileField(
            controller: controller,
            initialCountryCode: 'ID',
            languageCode: 'en',
          ),
        ),
      ),
    );
    return controller;
  }

  testWidgets('+62 number → Indonesia, national number in the field', (
    tester,
  ) async {
    final controller = await pump(tester, '+6285355270888');

    expect(find.text('+62'), findsOneWidget);
    expect(find.text('+93'), findsNothing);
    expect(controller.text, '85355270888');
  });

  testWidgets('empty → initialCountryCode (Indonesia)', (tester) async {
    await pump(tester, '');

    expect(find.text('+62'), findsOneWidget);
  });
}
