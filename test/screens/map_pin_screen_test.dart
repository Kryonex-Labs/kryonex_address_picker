import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';
import 'package:kryonex_address_picker/src/screens/map_pin_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../_support/fake_geolocator.dart';
import '../_support/map_http_overrides.dart';
import '../_support/mock_geocoding.dart';

Future<void> advance(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 75));
  }
}

MockGeocodingService _reverseService() {
  final service = MockGeocodingService();
  when(() => service.supportsAutocomplete).thenReturn(false);
  when(() => service.reverse(any(), any())).thenAnswer(
    (_) async => const StructuredAddress(
      displayName: 'MG Road, Bengaluru',
      latLng: LatLng(12.9716, 77.5946),
      street: 'MG Road',
      city: 'Bengaluru',
    ),
  );
  return service;
}

Future<void> pumpMapPin(
  WidgetTester tester, {
  required AddressPickerConfig config,
  LatLng? initialLatLng,
  ValueChanged<StructuredAddress>? onConfirm,
  VoidCallback? onSearchTap,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MapPinScreen(
        config: config,
        initialAddress: null,
        initialLatLng: initialLatLng ?? const LatLng(12.9716, 77.5946),
        onConfirm: onConfirm ?? (_) {},
        onSearchTap: onSearchTap ?? () {},
      ),
    ),
  );
  await advance(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installMapHttpOverrides();

  setUpAll(registerGeocodingFallbacks);

  setUp(() {
    installGeolocatorMock();
  });

  testWidgets('confirm is enabled immediately (no map interaction)', (
    tester,
  ) async {
    await pumpMapPin(
      tester,
      config: AddressPickerConfig(
        localeAwareSearch: false,
        geocodingService: _reverseService(),
      ),
    );

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirm location'),
    );
    expect(button.onPressed, isNotNull);

    await advance(tester);
  });

  testWidgets('pin tooltip hidden when showPinTooltip is false', (
    tester,
  ) async {
    await pumpMapPin(
      tester,
      config: AddressPickerConfig(
        localeAwareSearch: false,
        showPinTooltip: false,
        geocodingService: _reverseService(),
      ),
    );

    expect(find.text('Deliver to this location'), findsNothing);
    await advance(tester);
  });

  testWidgets('pin tooltip shown by default', (tester) async {
    await pumpMapPin(
      tester,
      config: AddressPickerConfig(
        localeAwareSearch: false,
        geocodingService: _reverseService(),
      ),
    );

    expect(find.text('Deliver to this location'), findsOneWidget);
    await advance(tester);
  });

  testWidgets('tapping search invokes onSearchTap (never exits picker)', (
    tester,
  ) async {
    var tapped = false;
    await pumpMapPin(
      tester,
      config: AddressPickerConfig(
        localeAwareSearch: false,
        geocodingService: _reverseService(),
      ),
      onSearchTap: () => tapped = true,
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tapped, isTrue);
    await advance(tester);
  });
}
