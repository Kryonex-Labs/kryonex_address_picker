import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// Produces the Material [ThemeData] for the picker subtree.
///
/// [FTheme] does not install a Material [Theme], so Material widgets used inside
/// the picker (Scaffold, AppBar, SnackBar, PopupMenuButton, IconButton,
/// Filled/Outlined buttons, TextField selection + handles) would otherwise
/// inherit the *host* app's ambient [ThemeData]. This derives a Material theme
/// from the resolved [FThemeData] instead, so picker visuals come only from the
/// resolved ForUI theme — never the host's ambient [Theme].
///
/// [hostMaterialTheme] is the host-provided `config.materialTheme` and must be
/// passed **only** when it is the winning theme source (i.e. `config.theme` is
/// null — same priority as `resolveTheme`). In that case it is honoured verbatim
/// (it was explicitly handed to the picker), with just its font family aligned
/// to the bridged typography so Material and ForUI widgets share one typeface.
/// Otherwise a [ThemeData] is built from the resolved [FThemeData]'s colors and
/// typography.
///
/// NOTE: forui's `FThemeData.toApproximateMaterialTheme()` is deliberately not
/// used here. forui 0.27 depends on the `material_ui` package (a republished
/// newer Material library), so that helper returns a `material_ui.ThemeData`,
/// which is a different type than the `flutter/material.dart` [ThemeData] the
/// host app and [Theme] widget use — it won't type-check against this SDK. We
/// therefore assemble a Flutter [ThemeData] from the resolved colors directly.
ThemeData pickerMaterialTheme({
  required FThemeData resolved,
  ThemeData? hostMaterialTheme,
}) {
  final colors = resolved.colors;
  final bodySm = resolved.typography.body.sm;
  final family = resolved.typography.body.fontFamily;

  if (hostMaterialTheme != null) {
    return hostMaterialTheme.copyWith(
      textTheme: hostMaterialTheme.textTheme.apply(fontFamily: family),
      primaryTextTheme: hostMaterialTheme.primaryTextTheme.apply(
        fontFamily: family,
      ),
    );
  }

  final base = ThemeData(
    useMaterial3: true,
    brightness: colors.brightness,
    colorScheme: ColorScheme(
      brightness: colors.brightness,
      primary: colors.primary,
      onPrimary: colors.primaryForeground,
      secondary: colors.secondary,
      onSecondary: colors.secondaryForeground,
      error: colors.error,
      onError: colors.errorForeground,
      surface: colors.background,
      onSurface: colors.foreground,
    ),
    fontFamily: family,
    scaffoldBackgroundColor: colors.background,
    // Match ForUI's own Material mapping: no ink splash.
    splashFactory: NoSplash.splashFactory,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.primary,
      selectionColor: colors.primary.withValues(alpha: 0.3),
      selectionHandleColor: colors.primary,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.foreground,
      contentTextStyle: bodySm.copyWith(color: colors.background),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.background,
      surfaceTintColor: Colors.transparent,
      textStyle: bodySm.copyWith(color: colors.foreground),
    ),
  );

  // Tint the default Material text so stray/unstyled Material text reads as the
  // picker's foreground, not the SDK default.
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: colors.foreground,
      displayColor: colors.foreground,
    ),
  );
}

/// Wraps [child] in the picker's Material [Theme] + ForUI [FTheme] so every
/// widget in the picker subtree — Material or ForUI, styled or not — reads from
/// [theme], never the host's ambient theme. Unstyled text picks up its colour
/// from the bridged Material `textTheme` (foreground), so no extra
/// [DefaultTextStyle] wrapper is needed.
///
/// Replaces the bare `FTheme(data: theme, child: Scaffold(...))` the three
/// screens used, which let the ambient Material theme leak into Material
/// widgets.
class PickerThemeScope extends StatelessWidget {
  const PickerThemeScope({
    super.key,
    required this.theme,
    required this.hostMaterialTheme,
    required this.child,
  });

  /// The resolved ForUI theme for the picker subtree.
  final FThemeData theme;

  /// `config.materialTheme` when it is the winning source (`config.theme` is
  /// null), else null. See [pickerMaterialTheme].
  final ThemeData? hostMaterialTheme;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: pickerMaterialTheme(
        resolved: theme,
        hostMaterialTheme: hostMaterialTheme,
      ),
      child: FTheme(data: theme, child: child),
    );
  }
}
