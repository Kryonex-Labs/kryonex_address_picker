import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:forui/forui.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';
import 'package:kryonex_address_picker/src/screens/home_screen.dart';
import 'package:kryonex_address_picker/src/widgets/address_tile.dart';
import 'package:mocktail/mocktail.dart';

import '../_support/fake_geolocator.dart';
import '../_support/mock_geocoding.dart';

SavedAddress _saved({
  String id = 'a1',
  String label = 'Alpha',
  AddressLabelType type = AddressLabelType.home,
  LatLng? latLng,
}) {
  return SavedAddress(
    id: id,
    label: label,
    type: type,
    address: StructuredAddress(
      displayName: '601, 6th floor, Rachana Eternia, Pune, Maharashtra',
      latLng: latLng ?? const LatLng(28.6139, 77.2090),
    ),
  );
}

Future<void> pumpHome(
  WidgetTester tester, {
  required AddressPickerConfig config,
  ValueChanged<SavedAddress>? onSavedSelected,
  ValueChanged<StructuredAddress>? onSearchResultSelected,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        config: config,
        onSearchResultSelected: onSearchResultSelected ?? (_) {},
        onUseCurrentLocation: (_) {},
        onAddNewAddress: () {},
        onSavedSelected: onSavedSelected ?? (_) {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(registerGeocodingFallbacks);

  setUp(() {
    installGeolocatorMock();
  });

  group('HomeScreen saved addresses', () {
    testWidgets('renders saved address rows', (tester) async {
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [
            _saved(label: 'Alpha'),
            _saved(id: 'b', label: 'Beta'),
          ],
        ),
      );

      expect(find.text('Saved addresses'), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('shows distance when current location is known', (
      tester,
    ) async {
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [_saved()],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('km'), findsOneWidget);
    });

    testWidgets('hides distance when location is not known', (tester) async {
      installGeolocatorMock(checkPermission: LocationPermission.denied);
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [_saved()],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('km'), findsNothing);
    });

    testWidgets('share/edit/delete hidden when callbacks are null', (
      tester,
    ) async {
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [_saved()],
        ),
      );

      expect(find.byIcon(FLucideIcons.share), findsNothing);
      expect(find.byIcon(FLucideIcons.ellipsisVertical), findsNothing);
    });

    testWidgets('share invoked when callback set', (tester) async {
      SavedAddress? shared;
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [_saved(label: 'Alpha')],
          onShareAddress: (a) => shared = a,
        ),
      );

      await tester.tap(find.byIcon(FLucideIcons.share));
      await tester.pumpAndSettle();
      expect(shared?.label, 'Alpha');
    });

    testWidgets('edit invoked from overflow menu when callback set', (
      tester,
    ) async {
      SavedAddress? edited;
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [_saved(label: 'Alpha')],
          onEditAddress: (a) => edited = a,
        ),
      );

      await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(edited?.label, 'Alpha');
    });

    testWidgets('delete removes the row when callback returns true', (
      tester,
    ) async {
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [
            _saved(id: 'a', label: 'Alpha'),
            _saved(id: 'b', label: 'Beta'),
          ],
          onDeleteAddress: (a) async => true,
        ),
      );

      expect(find.text('Alpha'), findsOneWidget);

      await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Alpha'), findsNothing);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('tapping a saved address reports it', (tester) async {
      SavedAddress? selected;
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          savedAddresses: [_saved(id: 'z', label: 'Alpha')],
        ),
        onSavedSelected: (a) => selected = a,
      );

      await tester.tap(find.text('Alpha'));
      await tester.pumpAndSettle();
      expect(selected?.id, 'z');
    });
  });

  group('HomeScreen request from friend', () {
    testWidgets('hidden when callback null', (tester) async {
      await pumpHome(
        tester,
        config: const AddressPickerConfig(localeAwareSearch: false),
      );
      expect(find.text('Request address from friend'), findsNothing);
    });

    testWidgets('shown when callback set', (tester) async {
      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          onRequestFromFriend: () {},
        ),
      );
      expect(find.text('Request address from friend'), findsOneWidget);
    });
  });

  group('HomeScreen search', () {
    testWidgets('typing shows inline results', (tester) async {
      const result = GeocodingResult(
        placeId: '1',
        displayName: 'Saved Place',
        lat: 12.9716,
        lon: 77.5946,
        addressParts: {'road': 'MG Road', 'city': 'Bengaluru'},
      );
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

      await pumpHome(
        tester,
        config: AddressPickerConfig(
          localeAwareSearch: false,
          geocodingService: service,
        ),
      );

      await tester.enterText(find.byType(TextField), 'MG');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(find.byType(AddressTile), findsOneWidget);
    });
  });
}
