/// The person who will receive a delivery at a saved address.
///
/// Collected on the receiver-details step when
/// [AddressPickerConfig.showReceiverDetails] is `true`.
class Receiver {
  const Receiver({
    required this.name,
    required this.phone,
    required this.dialCode,
  });

  /// Receiver's full name.
  final String name;

  /// Phone number, without the [dialCode] prefix.
  final String phone;

  /// International dialling code, including the leading `+` (e.g. `+91`).
  final String dialCode;

  /// Creates a copy with the given fields replaced.
  Receiver copyWith({String? name, String? phone, String? dialCode}) {
    return Receiver(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      dialCode: dialCode ?? this.dialCode,
    );
  }

  /// Serializes to JSON map for local persistence.
  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'dialCode': dialCode,
  };

  /// Deserializes from JSON map.
  factory Receiver.fromJson(Map<String, dynamic> json) {
    return Receiver(
      name: json['name'] as String,
      phone: json['phone'] as String,
      dialCode: json['dialCode'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Receiver &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          phone == other.phone &&
          dialCode == other.dialCode;

  @override
  int get hashCode => Object.hash(name, phone, dialCode);

  @override
  String toString() => 'Receiver(<redacted>)';
}
