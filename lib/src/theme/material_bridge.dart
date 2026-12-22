import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// Bridges a Material [ThemeData] into a ForUI [FThemeData].
///
/// Maps [ColorScheme] colors onto the ForUI [FColors] equivalents so
/// host apps get consistent theming without an explicit [FThemeData].
///
/// Mapped colors:
/// - `colorScheme.primary` → `FColors.primary`
/// - `colorScheme.onPrimary` → `FColors.primaryForeground`
/// - `colorScheme.secondary` → `FColors.secondary`
/// - `colorScheme.onSecondary` → `FColors.secondaryForeground`
/// - `colorScheme.surface` → `FColors.background`
/// - `colorScheme.onSurface` → `FColors.foreground`
/// - `colorScheme.outline` → `FColors.border`
/// - `colorScheme.surfaceContainerHighest` → `FColors.muted`
/// - `colorScheme.onSurfaceVariant` → `FColors.mutedForeground`
/// - `colorScheme.error` → `FColors.error` / `FColors.destructive`
/// - `colorScheme.onError` → `FColors.errorForeground` / `FColors.destructiveForeground`
/// - `colorScheme.surfaceContainerLow` → `FColors.card`
///
FThemeData bridgeFromMaterial(ThemeData material) {
  final base = material.brightness == Brightness.dark
      ? FTheme.neutral.dark.touch
      : FTheme.neutral.light.touch;

  final cs = material.colorScheme;

  final colors = base.colors.copyWith(
    primary: cs.primary,
    primaryForeground: cs.onPrimary,
    secondary: cs.secondary,
    secondaryForeground: cs.onSecondary,
    background: cs.surface,
    foreground: cs.onSurface,
    border: cs.outline,
    muted: cs.surfaceContainerHighest,
    mutedForeground: cs.onSurfaceVariant,
    destructive: cs.error,
    destructiveForeground: cs.onError,
    error: cs.error,
    errorForeground: cs.onError,
    card: cs.surfaceContainerLow,
  );

  // Bridge the host's font family so the picker reads as part of the host app
  // rather than falling back to ForUI's bundled Inter. Null (no host font) ->
  // ForUI default. The typeface cascades to every ForUI widget style because
  // FThemeData derives its component styles from the typography passed here.
  final fontFamily = material.textTheme.bodyMedium?.fontFamily;
  final typeface = FTypeface.inherit(
    colors: colors,
    touch: true,
    fontFamily: fontFamily ?? FTypeface.defaultFontFamily,
  );

  // ponytail: FThemeData(colors:, typography:, touch:) recomputes all widget
  // styles from the bridged colors + typography — no per-component copying.
  return FThemeData(
    colors: colors,
    typography: FTypography(display: typeface, body: typeface),
    touch: true,
  );
}

/// Resolves the [FThemeData] to use for the picker.
///
/// Priority order:
/// 1. Explicit [forUiTheme] (config.theme) if provided.
/// 2. Ambient ForUI [FTheme] from [context] — **skipped**. forui 0.27 exposes
///    no usable nullable ambient lookup: `InheritedThemeElement.of` is hidden
///    from forui's public barrel (`export … hide InheritedThemeElement`) and
///    `FTheme.of` always returns a non-null neutral fallback, so an ambient
///    `FTheme` cannot be distinguished from "no theme". Re-add this branch if a
///    future forui release ships a nullable lookup.
/// 3. [materialTheme] (config.materialTheme) bridged via [bridgeFromMaterial].
/// 4. forui neutral light/dark per [MediaQuery.platformBrightnessOf].
///
/// The ambient Material [Theme.of] is intentionally **not** auto-bridged — a
/// `MaterialApp`'s default theme would otherwise silently win.
FThemeData resolveTheme(
  BuildContext context, {
  FThemeData? forUiTheme,
  ThemeData? materialTheme,
}) {
  if (forUiTheme != null) return forUiTheme;
  if (materialTheme != null) return bridgeFromMaterial(materialTheme);

  return MediaQuery.platformBrightnessOf(context) == Brightness.dark
      ? FTheme.neutral.dark.touch
      : FTheme.neutral.light.touch;
}
