import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// A circular, outlined icon button with a semantic label.
///
/// Used for the back action (Home / Map pin) and other round controls.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    required this.colors,
    this.background,
    this.size = 44,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final FColors colors;

  /// Optional fill colour. Defaults to transparent.
  final Color? background;

  /// Diameter of the button.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: background ?? Colors.transparent,
        shape: CircleBorder(
          side: BorderSide(color: colors.border.withValues(alpha: 0.6)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: 20, color: colors.foreground),
          ),
        ),
      ),
    );
  }
}
