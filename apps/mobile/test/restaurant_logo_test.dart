import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/api_client.dart';
import 'package:food_delivery/restaurant_screens.dart';

class LogoApi extends ApiClient {
  int uploads = 0;
  Map<String, dynamic>? saved;
  @override
  Future<dynamic> upload(String path, List<int> bytes) async {
    expect(path, '/restaurant-onboarding/logos');
    uploads++;
    return {
      'id': 'uploaded-logo',
      'logoUrl': '/restaurant-onboarding/logos/uploaded-logo',
    };
  }

  @override
  Future<dynamic> request(
    String path, {
    Map<String, dynamic>? body,
    bool captureToken = false,
  }) async {
    saved = body;
    return {'id': 'restaurant', 'status': 'PENDING'};
  }
}

Future<void> openEditor(
  WidgetTester tester,
  LogoApi api,
  Uint8List? bytes,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    RestaurantEditor(api: api, pickLogo: () async => bytes),
              ),
            ),
            child: const Text('Open editor'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open editor'));
  await tester.pumpAndSettle();
}

Future<void> fillProfile(WidgetTester tester) async {
  for (final field in {
    'Restaurant name': 'Malabar Kitchen',
    'Pickup address': 'Malappuram, Kerala',
    'Pickup latitude': '11.074',
    'Pickup longitude': '76.0745',
    'Restaurant timezone': 'Asia/Kolkata',
  }.entries) {
    final finder = find.widgetWithText(TextFormField, field.key);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.enterText(finder, field.value);
  }
}

Future<void> press(WidgetTester tester, String label) async {
  final scrollable = find
      .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
      .first;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pump();
  await tester.scrollUntilVisible(
    find.text(label),
    220,
    scrollable: scrollable,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'registration requires a logo and submits the uploaded asset with the profile',
    (tester) async {
      final api = LogoApi();
      await openEditor(
        tester,
        api,
        File('test/fixtures/restaurant-logo.png').readAsBytesSync(),
      );
      await fillProfile(tester);
      await press(tester, 'Submit for review');
      expect(api.saved, isNull);
      expect(
        find.text('Upload your restaurant logo before submitting.'),
        findsOneWidget,
      );
      await press(tester, 'Upload restaurant logo');
      expect(api.uploads, 1);
      await press(tester, 'Submit for review');
      expect(api.saved?['logoId'], 'uploaded-logo');
      expect(api.saved?['name'], 'Malabar Kitchen');
      expect(find.text('Open editor'), findsOneWidget);
    },
  );

  testWidgets(
    'cancelled or oversized image selection cannot upload or submit a profile',
    (tester) async {
      final api = LogoApi();
      await openEditor(tester, api, null);
      await press(tester, 'Upload restaurant logo');
      expect(api.uploads, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      await openEditor(tester, api, Uint8List(5 * 1024 * 1024 + 1));
      await press(tester, 'Upload restaurant logo');
      expect(api.uploads, 0);
      expect(api.saved, isNull);
      expect(
        find.text('Choose a valid logo smaller than 5 MiB.'),
        findsOneWidget,
      );
    },
  );
}
