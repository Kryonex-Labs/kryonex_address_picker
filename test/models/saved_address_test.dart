import 'package:flutter_test/flutter_test.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';

import '../_support/fixtures.dart';

void main() {
  group('SavedAddress', () {
    SavedAddress build() => SavedAddress(
      id: 'home-1',
      label: 'Home',
      type: AddressLabelType.home,
      address: buildAddress(),
      details: AddressDetails(apt: '4B'),
      receiver: const Receiver(
        name: 'Alice',
        phone: '9876543210',
        dialCode: '+91',
      ),
    );

    test('JSON round-trip preserves all fields', () {
      final original = build();
      final restored = SavedAddress.fromJson(original.toJson());

      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
      expect(restored.type, AddressLabelType.home);
      expect(restored.receiver?.name, 'Alice');
      expect(restored.details?.apt, '4B');
    });

    test('JSON round-trip without details/receiver keeps them null', () {
      final original = SavedAddress(
        id: 'x',
        label: 'Other',
        type: AddressLabelType.other,
        address: buildAddress(),
      );
      final restored = SavedAddress.fromJson(original.toJson());

      expect(restored.details, isNull);
      expect(restored.receiver, isNull);
    });

    test('unknown type name deserializes to other', () {
      final json = build().toJson()..['type'] = 'bogus';
      expect(SavedAddress.fromJson(json).type, AddressLabelType.other);
    });

    test('copyWith replaces only given fields', () {
      final copy = build().copyWith(label: 'Casa');
      expect(copy.label, 'Casa');
      expect(copy.id, 'home-1');
    });

    test('AddressLabelType.maybeFromName parses or returns null', () {
      expect(AddressLabelType.maybeFromName('work'), AddressLabelType.work);
      expect(AddressLabelType.maybeFromName(null), isNull);
      expect(AddressLabelType.maybeFromName('nope'), isNull);
    });
  });
}
