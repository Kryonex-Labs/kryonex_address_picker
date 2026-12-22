import 'address_details.dart';
import 'address_label_type.dart';
import 'receiver.dart';
import 'structured_address.dart';

/// A host-owned saved address shown in the picker's saved-addresses list.
///
/// The host application owns the lifecycle of these (create / share / edit /
/// delete) — the picker only renders them and reports user intent through the
/// [AddressPickerConfig] callbacks.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.type,
    required this.address,
    this.details,
    this.receiver,
  });

  /// Stable host-assigned identifier.
  final String id;

  /// Human-readable label (e.g. "Home", "Mom's place").
  final String label;

  /// The kind of label.
  final AddressLabelType type;

  /// The geocoded, structured address.
  final StructuredAddress address;

  /// Optional delivery details.
  final AddressDetails? details;

  /// Optional receiver for this address.
  final Receiver? receiver;

  /// Creates a copy with the given fields replaced.
  SavedAddress copyWith({
    String? id,
    String? label,
    AddressLabelType? type,
    StructuredAddress? address,
    AddressDetails? details,
    Receiver? receiver,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      address: address ?? this.address,
      details: details ?? this.details,
      receiver: receiver ?? this.receiver,
    );
  }

  /// Serializes to JSON map for local persistence.
  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'type': type.name,
    'address': address.toJson(),
    'details': details?.toJson(),
    'receiver': receiver?.toJson(),
  };

  /// Deserializes from JSON map.
  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: json['id'] as String,
      label: json['label'] as String,
      type:
          AddressLabelType.maybeFromName(json['type'] as String?) ??
          AddressLabelType.other,
      address: StructuredAddress.fromJson(
        json['address'] as Map<String, dynamic>,
      ),
      details: json['details'] != null
          ? AddressDetails.fromJson(json['details'] as Map<String, dynamic>)
          : null,
      receiver: json['receiver'] != null
          ? Receiver.fromJson(json['receiver'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedAddress &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          label == other.label &&
          type == other.type &&
          address == other.address &&
          details == other.details &&
          receiver == other.receiver;

  @override
  int get hashCode => Object.hash(id, label, type, address, details, receiver);

  @override
  String toString() => 'SavedAddress($id, $type)';
}
