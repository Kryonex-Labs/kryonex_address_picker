import 'package:kryonex_address_picker/kryonex_address_picker.dart';

/// Host-owned sample saved addresses rendered on the picker's home screen.
///
/// In a real app these come from the host's own store (API / local DB). The
/// picker only renders them and reports intent via callbacks; the host owns
/// create / share / edit / delete.
List<SavedAddress> sampleSavedAddresses() => [
  SavedAddress(
    id: 'home-1',
    label: 'Home',
    type: AddressLabelType.home,
    address: const StructuredAddress(
      displayName: '12 Juhu Tara Road, Mumbai, 400049, India',
      latLng: LatLng(19.0896, 72.8262),
      houseNumber: '12',
      street: 'Juhu Tara Road',
      city: 'Mumbai',
      state: 'Maharashtra',
      postalCode: '400049',
      country: 'India',
      countryCode: 'in',
    ),
    details: AddressDetails(apt: 'Flat 4B', floor: '4th Floor'),
    receiver: const Receiver(
      name: 'Aarav Shah',
      phone: '9820012345',
      dialCode: '+91',
    ),
  ),
  SavedAddress(
    id: 'work-1',
    label: 'Work',
    type: AddressLabelType.work,
    address: const StructuredAddress(
      displayName: 'Bandra Kurla Complex, Mumbai, 400051, India',
      latLng: LatLng(19.0662, 72.8691),
      street: 'G Block BKC',
      city: 'Mumbai',
      state: 'Maharashtra',
      postalCode: '400051',
      country: 'India',
      countryCode: 'in',
    ),
    details: AddressDetails(deliveryNotes: 'Reception, Tower B'),
    receiver: const Receiver(
      name: 'Aarav Shah',
      phone: '9820012345',
      dialCode: '+91',
    ),
  ),
  SavedAddress(
    id: 'other-1',
    label: "Mom's place",
    type: AddressLabelType.other,
    address: const StructuredAddress(
      displayName: 'Koregaon Park, Pune, 411001, India',
      latLng: LatLng(18.5362, 73.8939),
      street: 'North Main Road',
      city: 'Pune',
      state: 'Maharashtra',
      postalCode: '411001',
      country: 'India',
      countryCode: 'in',
    ),
    receiver: const Receiver(
      name: 'Meera Shah',
      phone: '9890098900',
      dialCode: '+91',
    ),
  ),
];
