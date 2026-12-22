import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// Tooltip bubble shown above the centre pin on the map-pin screen. Drawn in the
/// resolved theme's inverted colours (foreground fill, background-coloured text)
/// so it reads consistently in light and dark themes.
class PinTooltip extends StatelessWidget {
  const PinTooltip({
    super.key,
    required this.title,
    required this.subtitle,
    required this.theme,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final FThemeData theme;
  final FColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        // Opaque fill so the title/subtitle stay legible over any map tile.
        color: colors.foreground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: colors.background,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: theme.typography.body.xs.copyWith(
              color: colors.background,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
