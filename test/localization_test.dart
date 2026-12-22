import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';
import 'package:kryonex_address_picker/src/screens/address_detail_screen.dart';
import 'package:kryonex_address_picker/src/screens/home_screen.dart';
import 'package:kryonex_address_picker/src/screens/map_pin_screen.dart';
import 'package:mocktail/mocktail.dart';

import '_support/fake_geolocator.dart';
import '_support/map_http_overrides.dart';
import '_support/mock_geocoding.dart';

Future<void> advance(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 75));
  }
}

const _strings = AddressPickerStrings(
  homeTitle: 'X-Home',
  searchHint: 'X-SearchHint',
  useCurrentLocation: 'X-CurrentLocation',
  addNewAddress: 'X-AddNew',
  requestFromFriend: 'X-RequestFriend',
  savedAddresses: 'X-Saved',
  mapTitle: 'X-MapTitle',
  mapSearchHint: 'X-MapSearchHint',
  pinTooltipTitle: 'X-TooltipTitle',
  pinTooltipSubtitle: 'X-TooltipSubtitle',
  confirmLocation: 'X-Confirm',
  selectLocationPrompt: 'X-Prompt',
);

MockGeocodingService _reverseService() {
  final service = MockGeocodingService();
  when(() => service.supportsAutocomplete).thenReturn(false);
  when(() => service.reverse(any(), any())).thenAnswer(
    (_) async => const StructuredAddress(
      displayName: 'MG Road',
      latLng: LatLng(12.9716, 77.5946),
    ),
  );
  return service;
}

const _detailStrings = AddressPickerStrings(
  detailsTitle: 'X-Details',
  changeLocation: 'X-Change',
  addAddressSectionTitle: 'X-AddAddress',
  labelSectionTitle: 'X-LabelSection',
  customLabelTitle: 'X-CustomTitle',
  customLabelHint: 'X-CustomHint',
  receiverSectionTitle: 'X-Receiver',
  saveAddress: 'X-Save',
);

StructuredAddress _address() => const StructuredAddress(
  displayName: 'MG Road, Bengaluru',
  latLng: LatLng(12.9716, 77.5946),
  street: 'MG Road',
  city: 'Bengaluru',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installMapHttpOverrides();

  setUpAll(registerGeocodingFallbacks);

  setUp(() {
    installGeolocatorMock();
  });

  testWidgets('custom strings render on Home', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          config: AddressPickerConfig(
            localeAwareSearch: false,
            strings: _strings,
            onRequestFromFriend: () {},
          ),
          onSearchResultSelected: (_) {},
          onUseCurrentLocation: (_) {},
          onAddNewAddress: () {},
          onSavedSelected: (_) {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('X-Home'), findsOneWidget);
    expect(find.text('X-CurrentLocation'), findsOneWidget);
    expect(find.text('X-AddNew'), findsOneWidget);
    expect(find.text('X-RequestFriend'), findsOneWidget);
  });

  testWidgets('custom strings render on MapPin', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MapPinScreen(
          config: AddressPickerConfig(
            localeAwareSearch: false,
            strings: _strings,
            geocodingService: _reverseService(),
          ),
          initialAddress: null,
          initialLatLng: const LatLng(12.9716, 77.5946),
          onConfirm: (_) {},
          onSearchTap: () {},
        ),
      ),
    );
    await advance(tester);

    expect(find.text('X-MapTitle'), findsOneWidget);
    expect(find.text('X-TooltipTitle'), findsOneWidget);
    expect(find.text('X-Confirm'), findsOneWidget);
    await advance(tester);
  });

  testWidgets('custom strings render on Details', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DetailsScreen(
          config: const AddressPickerConfig(
            localeAwareSearch: false,
            strings: _detailStrings,
          ),
          address: _address(),
          onChange: () {},
          onSave: (_) {},
        ),
      ),
    );
    await advance(tester);

    expect(find.text('X-Details'), findsOneWidget);
    expect(find.text('X-Change'), findsOneWidget);
    expect(find.text('X-AddAddress'), findsOneWidget);
    expect(find.text('X-Save'), findsOneWidget);
    await advance(tester);
  });

  testWidgets('Details renders under RTL without exceptions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DetailsScreen(
            config: AddressPickerConfig(
              localeAwareSearch: false,
              onPickContact: () async => (name: 'n', phone: 'p'),
            ),
            address: _address(),
            onChange: () {},
            onSave: (_) {},
          ),
        ),
      ),
    );
    await advance(tester);

    expect(tester.takeException(), isNull);
    await advance(tester);
  });

  testWidgets('Home renders under RTL without exceptions or overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: HomeScreen(
            config: AddressPickerConfig(
              localeAwareSearch: false,
              onRequestFromFriend: () {},
              savedAddresses: const [
                SavedAddress(
                  id: 'a',
                  label: 'البيت',
                  type: AddressLabelType.home,
                  address: StructuredAddress(
                    displayName: 'شارع، مدينة، ولاية',
                    latLng: LatLng(28.6139, 77.2090),
                  ),
                ),
              ],
              onShareAddress: (_) {},
              onEditAddress: (_) {},
              onDeleteAddress: (_) async => true,
            ),
            onSearchResultSelected: (_) {},
            onUseCurrentLocation: (_) {},
            onAddNewAddress: () {},
            onSavedSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
