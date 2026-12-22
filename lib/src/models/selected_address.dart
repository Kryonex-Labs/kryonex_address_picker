import 'address_details.dart';
import 'address_label_type.dart';
import 'receiver.dart';
import 'saved_address.dart';
import 'structured_address.dart';

/// The composite result returned by the address picker.
///
/// Contains the geocoded [address] and optional [details] collected
/// on the detail screen. If [AddressPickerConfig.showDetailScreen] is
/// `false`, [details] will be `null`.
///
/// When the user picked an existing [SavedAddress], [savedAddressId] is
/// non-null (see [isSaved]) and the label/receiver fields are populated from
/// that saved address. This is a deliberately flat shape rather than a sealed
/// union.
class SelectedAddress {
  const SelectedAddress({
    required this.address,
    this.details,
    this.label,
    this.labelType,
    this.receiver,
    this.savedAddressId,
  });

  /// The geocoded, structured address.
  final StructuredAddress address;

  /// Optional delivery details (apt, floor, notes).
  final AddressDetails? details;

  /// Optional human-readable label (e.g. "Home").
  final String? label;

  /// Optional label kind.
  final AddressLabelType? labelType;

  /// Optional receiver for this address.
  final Receiver? receiver;

  /// Non-null when the user selected an existing saved address; holds that
  /// address's [SavedAddress.id].
  final String? savedAddressId;

  /// Whether this selection came from an existing saved address.
  bool get isSaved => savedAddressId != null;

  /// Builds a [SelectedAddress] from a [SavedAddress] the user picked.
  factory SelectedAddress.fromSaved(SavedAddress saved) {
    return SelectedAddress(
      address: saved.address,
      details: saved.details,
      label: saved.label,
      labelType: saved.type,
      receiver: saved.receiver,
      savedAddressId: saved.id,
    );
  }

  /// Creates a copy with the given fields replaced.
  SelectedAddress copyWith({
    StructuredAddress? address,
    AddressDetails? details,
    String? label,
    AddressLabelType? labelType,
    Receiver? receiver,
    String? savedAddressId,
  }) {
    return SelectedAddress(
      address: address ?? this.address,
      details: details ?? this.details,
      label: label ?? this.label,
      labelType: labelType ?? this.labelType,
      receiver: receiver ?? this.receiver,
      savedAddressId: savedAddressId ?? this.savedAddressId,
    );
  }

  /// Serializes to JSON map for local persistence.
  Map<String, dynamic> toJson() => {
    'address': address.toJson(),
    'details': details?.toJson(),
    'label': label,
    'labelType': labelType?.name,
    'receiver': receiver?.toJson(),
    'savedAddressId': savedAddressId,
  };

  /// Deserializes from JSON map.
  factory SelectedAddress.fromJson(Map<String, dynamic> json) {
    return SelectedAddress(
      address: StructuredAddress.fromJson(
        json['address'] as Map<String, dynamic>,
      ),
      details: json['details'] != null
          ? AddressDetails.fromJson(json['details'] as Map<String, dynamic>)
          : null,
      label: json['label'] as String?,
      labelType: AddressLabelType.maybeFromName(json['labelType'] as String?),
      receiver: json['receiver'] != null
          ? Receiver.fromJson(json['receiver'] as Map<String, dynamic>)
          : null,
      savedAddressId: json['savedAddressId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectedAddress &&
          runtimeType == other.runtimeType &&
          address == other.address &&
          details == other.details &&
          label == other.label &&
          labelType == other.labelType &&
          receiver == other.receiver &&
          savedAddressId == other.savedAddressId;

  @override
  int get hashCode =>
      Object.hash(address, details, label, labelType, receiver, savedAddressId);

  @override
  String toString() =>
      'SelectedAddress(<redacted>, savedAddressId: $savedAddressId)';
}
