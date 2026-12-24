import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';
import 'package:kryonex_address_picker/src/widgets/address_tile.dart';
import 'package:kryonex_address_picker/src/widgets/map_pin.dart';
import 'package:mocktail/mocktail.dart';

import '../_support/fake_geolocator.dart';
import '../_support/map_http_overrides.dart';
import '../_support/mock_geocoding.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Host widget that opens the picker and exposes the result.
// ─────────────────────────────────────────────────────────────────────────────

class _Host extends StatefulWidget {
  const _Host({
    required this.config,
    this.initialLatLng,
    this.initialLabelType,
    this.initialLabel,
  });
  final AddressPickerConfig config;
  final LatLng? initialLatLng;
  final AddressLabelType? initialLabelType;
  final String? initialLabel;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  SelectedAddress? result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ElevatedButton(
            onPressed: () async {
              final r = await showAddressPicker(
                context,
                config: widget.config,
                initialLatLng: widget.initialLatLng,
                initialLabelType: widget.initialLabelType,
                initialLabel: widget.initialLabel,
              );
              if (mounted) setState(() => result = r);
            },
            child: const Text('open'),
          ),
          if (result != null) Text('result:${result!.address.displayName}'),
          if (result?.savedAddressId != null)
            Text('savedId:${result!.savedAddressId}'),
          if (result?.label != null) Text('label:${result!.label}'),
          if (result?.receiver != null)
            Text('receiver:${result!.receiver!.name}'),
        ],
      ),
    );
  }
}

Widget buildHost({
  AddressPickerConfig config = const AddressPickerConfig(),
  LatLng? initialLatLng,
  AddressLabelType? initialLabelType,
  String? initialLabel,
  ThemeData? appTheme,
}) {
  return MaterialApp(
    theme: appTheme,
    home: _Host(
      config: config,
      initialLatLng: initialLatLng,
      initialLabelType: initialLabelType,
      initialLabel: initialLabel,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

Future<void> advance(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 75));
  }
}

Future<void> openPicker(WidgetTester t) async {
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

/// Builds a mock geocoding service whose `search`/`reverse` return [result].
MockGeocodingService mockSearchService(GeocodingResult result) {
  final service = MockGeocodingService();
  when(() => service.supportsAutocomplete).thenReturn(false);
  when(
    () => service.search(
      any(),
      countryCodes: any(named: 'countryCodes'),
      lang: any(named: 'lang'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => [result]);
  when(() => service.reverse(any(), any()))
      .thenAnswer((_) async => result.toStructuredAddress());
  return service;
}

Future<void> selectViaSearch(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await tester.tap(find.byType(AddressTile));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installMapHttpOverrides();

  setUpAll(registerGeocodingFallbacks);

  setUp(() {
    installGeolocatorMock();
  });

  const result = GeocodingResult(
    placeId: '1',
    displayName: 'Saved Place',
    lat: 12.9716,
    lon: 77.5946,
    addressParts: {'road': 'MG Road', 'city': 'Bengaluru'},
  );

  group('showAddressPicker flow', () {
    testWidgets('dismissal returns null: back from Home', (tester) async {
      await tester.pumpWidget(
        buildHost(config: const AddressPickerConfig(localeAwareSearch: false)),
      );

      await openPicker(tester);
      expect(find.text('Select location'), findsOneWidget);

      await tester.tap(find.byIcon(FLucideIcons.arrowLeft));
      await tester.pumpAndSettle();

      expect(find.text('open'), findsOneWidget);
      expect(find.textContaining('result:'), findsNothing);
    });

    testWidgets('"Add new address" navigates to the map-pin screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildHost(
          config: AddressPickerConfig(
            localeAwareSearch: false,
            geocodingService: mockSearchService(result),
          ),
        ),
      );

      await openPicker(tester);
      expect(find.text('Select location'), findsOneWidget);

      await tester.tap(find.text('Add new address'));
      await advance(tester);

      expect(find.text('Select your location'), findsOneWidget);
      await advance(tester);
    });

    testWidgets(
      'select search result → map pin → confirm → returns (no details)',
      (tester) async {
        await tester.pumpWidget(
          buildHost(
            config: AddressPickerConfig(
              showDetailScreen: false,
              localeAwareSearch: false,
              geocodingService: mockSearchService(result),
            ),
          ),
        );

        await openPicker(tester);
        await selectViaSearch(tester, 'Saved');
        await advance(tester);

        expect(find.text('Select your location'), findsOneWidget);

        await tester.tap(find.text('Confirm location'));
        await advance(tester);
        await advance(tester);

        expect(find.text('result:${result.displayName}'), findsOneWidget);
      },
    );

    testWidgets('double-tap Confirm returns once; host route survives', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildHost(
          config: AddressPickerConfig(
            showDetailScreen: false,
            localeAwareSearch: false,
            geocodingService: mockSearchService(result),
          ),
        ),
      );

      await openPicker(tester);
      await selectViaSearch(tester, 'Saved');
      await advance(tester);
      expect(find.text('Select your location'), findsOneWidget);

      // Two taps dispatched before the pop settles — the re-entry guard must
      // deliver the result once and never pop past the host's own route.
      await tester.tap(find.text('Confirm location'), warnIfMissed: false);
      await tester.tap(find.text('Confirm location'), warnIfMissed: false);
      await advance(tester);
      await advance(tester);

      expect(find.text('result:${result.displayName}'), findsOneWidget);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets(
      'search → map pin → confirm → details → save returns full result',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(900, 2200));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          buildHost(
            config: AddressPickerConfig(
              showDetailScreen: true,
              localeAwareSearch: false,
              detailFields: const [AddressFieldSpec.landmarkAndArea],
              geocodingService: mockSearchService(result),
            ),
          ),
        );

        await openPicker(tester);
        await selectViaSearch(tester, 'Saved');
        await advance(tester);

        expect(find.text('Select your location'), findsOneWidget);

        await tester.tap(find.text('Confirm location'));
        await advance(tester);

        // Full-page details screen.
        expect(find.text('Add Address Details'), findsOneWidget);
        expect(find.text('Save address'), findsOneWidget);

        // Pick a label and a receiver, then save (landmark field is optional).
        await tester.tap(find.text('Home'));
        await advance(tester);
        await tester.enterText(find.byType(EditableText).at(1), 'Alex');
        await advance(tester);

        await tester.tap(find.text('Save address'));
        await advance(tester);
        await advance(tester);

        expect(find.text('result:${result.displayName}'), findsOneWidget);
        expect(find.text('label:Home'), findsOneWidget);
        expect(find.text('receiver:Alex'), findsOneWidget);
      },
    );

    testWidgets(
      'Change on details pops back to the map, then re-confirm works',
      (tester) async {
        await tester.pumpWidget(
          buildHost(
            config: AddressPickerConfig(
              showDetailScreen: true,
              localeAwareSearch: false,
              detailFields: const [AddressFieldSpec.landmarkAndArea],
              geocodingService: mockSearchService(result),
            ),
          ),
        );

        await openPicker(tester);
        await selectViaSearch(tester, 'Saved');
        await advance(tester);
        await tester.tap(find.text('Confirm location'));
        await advance(tester);

        expect(find.text('Add Address Details'), findsOneWidget);

        // Change → back to the map-pin screen.
        await tester.tap(find.text('Change'));
        await advance(tester);
        expect(find.text('Select your location'), findsOneWidget);
        expect(find.text('Add Address Details'), findsNothing);

        // Confirm again → details again → save.
        await tester.tap(find.text('Confirm location'));
        await advance(tester);
        expect(find.text('Add Address Details'), findsOneWidget);

        await tester.tap(find.text('Save address'));
        await advance(tester);
        await advance(tester);

        expect(find.text('result:${result.displayName}'), findsOneWidget);
      },
    );

    testWidgets('initialLatLng opens the map-pin screen directly', (
      tester,
    ) async {
      const point = LatLng(12.34, 56.78);
      await tester.pumpWidget(
        buildHost(
          config: AddressPickerConfig(
            localeAwareSearch: false,
            geocodingService: mockSearchService(result),
          ),
          initialLatLng: point,
        ),
      );

      await tester.tap(find.text('open'));
      await advance(tester);

      expect(find.text('Select your location'), findsOneWidget);
      expect(find.text('Select location'), findsNothing);

      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.options.initialCenter, point);
      expect(find.byType(MapPin), findsOneWidget);

      await advance(tester);
    });

    testWidgets('edit flow: initial label reaches the details screen', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(900, 2200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        buildHost(
          config: AddressPickerConfig(
            localeAwareSearch: false,
            showReceiverDetails: false,
            detailFields: const [AddressFieldSpec.landmarkAndArea],
            geocodingService: mockSearchService(result),
          ),
          initialLatLng: const LatLng(12.34, 56.78),
          initialLabelType: AddressLabelType.other,
          initialLabel: 'Clinic',
        ),
      );

      await tester.tap(find.text('open'));
      await advance(tester);
      await tester.tap(find.text('Confirm location'));
      await advance(tester);
      expect(find.text('Add Address Details'), findsOneWidget);

      await tester.tap(find.text('Save address'));
      await advance(tester);
      await advance(tester);

      expect(find.text('label:Clinic'), findsOneWidget);
    });

    testWidgets('map-root search pushes Home and never exits the picker', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildHost(
          config: AddressPickerConfig(
            localeAwareSearch: false,
            geocodingService: mockSearchService(result),
          ),
          initialLatLng: const LatLng(12.34, 56.78),
        ),
      );

      await tester.tap(find.text('open'));
      await advance(tester);
      expect(find.text('Select your location'), findsOneWidget);

      // Tapping the read-only search field pushes Home rather than popping out.
      await tester.tap(find.byType(TextField));
      await advance(tester);

      expect(find.text('Select location'), findsOneWidget);
      expect(find.textContaining('result:'), findsNothing);
      await advance(tester);
    });

    testWidgets('ambient host theme does not leak into the picker subtree', (
      tester,
    ) async {
      final neutral = FTheme.neutral.light.touch;
      await tester.pumpWidget(
        buildHost(
          config: const AddressPickerConfig(localeAwareSearch: false),
          appTheme: ThemeData(
            fontFamily: 'AmbientFont',
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.dark,
            ),
          ),
        ),
      );

      await openPicker(tester);
      expect(find.text('Select location'), findsOneWidget);

      // Material Theme resolved from inside the picker subtree is the picker's
      // (ForUI neutral), not the ambient host theme.
      final inner = Theme.of(tester.element(find.text('Select location')));
      expect(inner.textTheme.bodyMedium?.fontFamily, isNot('AmbientFont'));
      expect(inner.colorScheme.primary, neutral.colors.primary);

      // The picker Scaffold draws its background from the neutral theme.
      final scaffolds = tester.widgetList<Scaffold>(find.byType(Scaffold));
      expect(
        scaffolds.any((s) => s.backgroundColor == neutral.colors.background),
        isTrue,
      );
    });

    testWidgets('without initialLatLng shows Home', (tester) async {
      await tester.pumpWidget(
        buildHost(config: const AddressPickerConfig(localeAwareSearch: false)),
      );

      await openPicker(tester);

      expect(find.text('Select location'), findsOneWidget);
      expect(find.text('Select your location'), findsNothing);
    });
  });
}
