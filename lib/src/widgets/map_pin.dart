import 'package:flutter/material.dart';

/// Custom map pin marker for the confirmation screen.
///
/// A simple drop-pin icon rendered as a Flutter widget so it can
/// be used with [flutter_map]'s [Marker] widget builder.
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.color,
    this.size = 40.0,
    this.semanticLabel = 'Selected location pin',
  });

  /// The size of the pin icon.
  final double size;

  /// Pin colour. Passed explicitly from the resolved ForUI theme (usually
  /// `FColors.primary`) — this widget is not exported, so every call site
  /// supplies it rather than reading the ambient theme.
  final Color color;

  /// Accessibility label announced for the pin. Hosts localize this via
  /// [AddressPickerStrings.pinSemanticLabel].
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.location_pin,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
