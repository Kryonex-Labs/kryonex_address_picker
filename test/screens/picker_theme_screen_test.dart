import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';
import 'package:kryonex_address_picker/src/screens/map_pin_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../_support/fake_geolocator.dart';
import '../_support/map_http_overrides.dart';
import '../_support/mock_geocoding.dart';

Future<void> _advance(WidgetTester t) async {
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

Future<void> _pump(
  WidgetTester tester, {
  required AddressPickerConfig config,
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: textScaler),
        child: MapPinScreen(
          config: config,
          initialAddress: null,
          initialLatLng: const LatLng(12.9716, 77.5946),
          onConfirm: (_) {},
          onSearchTap: () {},
        ),
      ),
    ),
  );
  await _advance(tester);
}

Color? _confirmButtonBackground(WidgetTester tester) {
  final button = tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Confirm location'),
  );
  return button.style?.backgroundColor?.resolve(<WidgetState>{});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installMapHttpOverrides();

  setUpAll(registerGeocodingFallbacks);
  setUp(installGeolocatorMock);

  testWidgets(
    'bridged Material theme drives confirm colour and title font family',
    (tester) async {
      final hostScheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
      await _pump(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          geocodingService: _reverseService(),
          materialTheme: ThemeData(
            fontFamily: 'HostFont',
            colorScheme: hostScheme,
          ),
        ),
      );

      expect(_confirmButtonBackground(tester), hostScheme.primary);

      final title = tester.widget<Text>(find.text('Select your location'));
      expect(title.style?.fontFamily, 'HostFont');

      await _advance(tester);
    },
  );

  testWidgets(
    'no picker theme under an indigo MaterialApp uses ForUI neutral, not Material',
    (tester) async {
      final indigo = ColorScheme.fromSeed(seedColor: Colors.indigo).primary;
      final neutralPrimary = FTheme.neutral.light.touch.colors.primary;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          ),
          home: MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.light),
            child: MapPinScreen(
              config: AddressPickerConfig(
                localeAwareSearch: false,
                geocodingService: _reverseService(),
              ),
              initialAddress: null,
              initialLatLng: const LatLng(12.9716, 77.5946),
              onConfirm: (_) {},
              onSearchTap: () {},
            ),
          ),
        ),
      );
      await _advance(tester);

      final pin = tester.widget<Icon>(find.byIcon(Icons.location_pin));
      expect(pin.color, neutralPrimary);
      expect(pin.color, isNot(indigo));
      expect(_confirmButtonBackground(tester), neutralPrimary);

      await _advance(tester);
    },
  );

  testWidgets('OSM attribution renders exactly one copyright symbol', (
    tester,
  ) async {
    await _pump(
      tester,
      config: AddressPickerConfig(
        localeAwareSearch: false,
        geocodingService: _reverseService(),
      ),
    );

    final finder = find.textContaining('©');
    expect(finder, findsOneWidget);
    final text = tester.widget<Text>(finder).data!;
    expect('©'.allMatches(text).length, 1);
    expect(text, '© OpenStreetMap contributors');

    await _advance(tester);
  });

  testWidgets('app bar title does not overflow at textScaler 1.5', (
    tester,
  ) async {
    await _pump(
      tester,
      textScaler: const TextScaler.linear(1.5),
      config: AddressPickerConfig(
        localeAwareSearch: false,
        geocodingService: _reverseService(),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Select your location'), findsOneWidget);

    await _advance(tester);
  });
}
