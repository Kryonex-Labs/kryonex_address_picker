import 'package:flutter_test/flutter_test.dart';
import 'package:kryonex_address_picker/kryonex_address_picker.dart';

void main() {
  group('Receiver', () {
    const receiver = Receiver(
      name: 'Alice',
      phone: '9876543210',
      dialCode: '+91',
    );

    test('JSON round-trip preserves all fields', () {
      final restored = Receiver.fromJson(receiver.toJson());
      expect(restored, receiver);
      expect(restored.hashCode, receiver.hashCode);
    });

    test('copyWith replaces only given fields', () {
      final copy = receiver.copyWith(phone: '111');
      expect(copy.phone, '111');
      expect(copy.name, 'Alice');
      expect(copy.dialCode, '+91');
    });

    test('equality compares all fields', () {
      expect(
        receiver,
        const Receiver(name: 'Alice', phone: '9876543210', dialCode: '+91'),
      );
      expect(
        receiver,
        isNot(
          const Receiver(name: 'Bob', phone: '9876543210', dialCode: '+91'),
        ),
      );
    });
  });
}
