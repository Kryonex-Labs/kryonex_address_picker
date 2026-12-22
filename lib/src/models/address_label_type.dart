/// The kind of label attached to a saved address.
///
/// [custom] is used when the user names a label that is not one of the
/// built-in presets (e.g. "Mom's place").
enum AddressLabelType {
  /// Home address.
  home,

  /// Work address.
  work,

  /// A generic "other" address.
  other,

  /// A user-named custom label.
  custom;

  /// Parses an [AddressLabelType] from its [name], or `null` if [name] is
  /// `null` or does not match a known value.
  static AddressLabelType? maybeFromName(String? name) {
    if (name == null) return null;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
