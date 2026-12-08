import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> enterCustomerLocation(
  WidgetTester tester, {
  bool settle = true,
}) async {
  for (final field in {
    'Area or address (optional)': 'Malappuram, Kerala',
    'Latitude': '11.074',
    'Longitude': '76.0745',
  }.entries) {
    await tester.enterText(
      find.widgetWithText(TextFormField, field.key),
      field.value,
    );
  }
  await tester.ensureVisible(find.text('Check this location'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Check this location'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> enterCustomerAddress(WidgetTester tester) async {
  for (final field in {
    'Building, street and area': 'Home, Malappuram, Kerala',
    'Contact number': '9876543210',
    'Latitude': '11.074',
    'Longitude': '76.0745',
  }.entries) {
    final input = find.widgetWithText(TextFormField, field.key);
    await tester.ensureVisible(input);
    await tester.pumpAndSettle();
    await tester.enterText(input, field.value);
  }
  await tester.ensureVisible(find.text('Use this address'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Use this address'));
  await tester.pumpAndSettle();
}
