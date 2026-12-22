import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';

void main() {
  group('map provider', () {
    test('defaults to OpenStreetMap', () {
      const config = AddressPickerConfig();

      expect(config.mapProvider, AddressPickerMapProvider.openStreetMap);
    });

    test('can select Google Maps', () {
      const config = AddressPickerConfig(
        mapProvider: AddressPickerMapProvider.googleMaps,
      );

      expect(config.mapProvider, AddressPickerMapProvider.googleMaps);
    });
  });

  group('AddressPickerConfig defaults', () {
    test('mapDarkMode defaults to auto', () {
      const config = AddressPickerConfig();
      expect(config.mapDarkMode, MapDarkMode.auto);
    });

    test('pinBuilder defaults to null', () {
      const config = AddressPickerConfig();
      expect(config.pinBuilder, isNull);
    });

    test('confirmButtonStyle defaults to null', () {
      const config = AddressPickerConfig();
      expect(config.confirmButtonStyle, isNull);
    });

    test('attributionStyle defaults to AddressPickerAttribution.osm', () {
      const config = AddressPickerConfig();
      expect(config.attributionStyle, isNotNull);
      expect(config.attributionStyle?.text, '© OpenStreetMap contributors');
    });

    test('attributionStyle can be explicitly set to null', () {
      const config = AddressPickerConfig(attributionStyle: null);
      expect(config.attributionStyle, isNull);
    });

    test('redesign defaults are settled', () {
      const config = AddressPickerConfig();
      expect(config.savedAddresses, isEmpty);
      expect(config.osmUserAgentPackageName, 'com.kryonex.address_picker');
      expect(config.showPinTooltip, isTrue);
      expect(config.showReceiverDetails, isTrue);
      expect(config.labelOptions, const [
        AddressLabelType.home,
        AddressLabelType.work,
        AddressLabelType.other,
      ]);
      expect(config.dialCode, '+91');
      expect(config.requestFromFriendIcon, FLucideIcons.messageCircle);
      expect(config.searchLanguage, isNull);
      expect(config.onShareAddress, isNull);
      expect(config.onPickContact, isNull);
    });

    test('strings default to const AddressPickerStrings', () {
      const config = AddressPickerConfig();
      expect(config.strings.searchHint, 'Search address');
      expect(config.strings.saveAddress, 'Save address');
      expect(config.strings.confirmLocation, 'Confirm location');
    });

    test('effectiveDetailFields defaults to AddressFieldSpec.defaults', () {
      const config = AddressPickerConfig();
      expect(config.effectiveDetailFields, AddressFieldSpec.defaults);
    });
  });

  group('AddressPickerAttribution.osm', () {
    test('has expected OSM text', () {
      expect(AddressPickerAttribution.osm.text, '© OpenStreetMap contributors');
    });

    test('has OSM copyright URI', () {
      expect(
        AddressPickerAttribution.osm.uri,
        'https://openstreetmap.org/copyright',
      );
    });

    test('anchors to bottomLeft so it clears the locate-me FAB', () {
      expect(
        AddressPickerAttribution.osm.alignment,
        MapAttributionAlignment.bottomLeft,
      );
    });
  });

  group('MapDarkMode enum', () {
    test('has three values: auto, light, dark', () {
      expect(MapDarkMode.values, [
        MapDarkMode.auto,
        MapDarkMode.light,
        MapDarkMode.dark,
      ]);
    });
  });
}
