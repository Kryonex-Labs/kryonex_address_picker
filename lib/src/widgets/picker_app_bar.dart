import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';

import '../theme/picker_theme.dart';

/// Shared app bar for the picker screens: a configurable back button, a small
/// gap, and a single-line ellipsized title, all drawn from the resolved
/// [FThemeData]. Extracted so the three screens stay visually identical.
class PickerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PickerAppBar({
    super.key,
    required this.title,
    required this.theme,
    required this.colors,
    required this.backSemanticLabel,
    required this.onBack,
    this.backButtonStyle = PickerBackButtonStyle.plain,
  });

  final String title;
  final FThemeData theme;
  final FColors colors;
  final String backSemanticLabel;
  final VoidCallback onBack;
  final PickerBackButtonStyle backButtonStyle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: colors.background,
      foregroundColor: colors.foreground,
      surfaceTintColor: Colors.transparent,
      // Status-bar icon brightness follows the resolved theme, not the host's.
      systemOverlayStyle: colors.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      elevation: 0,
      titleSpacing: 8,
      leadingWidth: 72,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: 16),
        child: _BackButton(
          style: backButtonStyle,
          colors: colors,
          semanticLabel: backSemanticLabel,
          onBack: onBack,
        ),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.typography.body.xl.copyWith(
          color: colors.foreground,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}

/// Key on the visible circle drawn by the outlined / filled back-button styles
/// (absent for the plain style). Exposed for widget tests.
const pickerBackButtonCircleKey = ValueKey('pickerBackButtonCircle');

/// Back button honouring [PickerBackButtonStyle]. Keeps a 48dp tap target and a
/// 24dp icon that flips under RTL across all three styles. Exposes a single
/// merged semantics node (button + label + tap action).
class _BackButton extends StatelessWidget {
  const _BackButton({
    required this.style,
    required this.colors,
    required this.semanticLabel,
    required this.onBack,
  });

  final PickerBackButtonStyle style;
  final FColors colors;
  final String semanticLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final icon = Icon(
      isRtl ? FLucideIcons.arrowRight : FLucideIcons.arrowLeft,
      size: 24,
      color: colors.foreground,
    );

    final Widget visual = switch (style) {
      PickerBackButtonStyle.plain => icon,
      PickerBackButtonStyle.outlined => Container(
        key: pickerBackButtonCircleKey,
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.border),
        ),
        child: Center(child: icon),
      ),
      PickerBackButtonStyle.filled => Container(
        key: pickerBackButtonCircleKey,
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.secondary,
        ),
        child: Center(child: icon),
      ),
    };

    // Ripple radius matches the 40dp visible circle for outlined/filled; the
    // plain style keeps the larger 24dp ripple of the bare icon.
    final rippleRadius = style == PickerBackButtonStyle.plain ? 24.0 : 20.0;

    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onBack,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onBack,
        radius: rippleRadius,
        customBorder: const CircleBorder(),
        child: SizedBox(width: 48, height: 48, child: Center(child: visual)),
      ),
    );
  }
}
