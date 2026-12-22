import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// A rounded, outlined search field with an animated focus border, a leading
/// search icon, and an optional inline clear button.
///
/// Works in two modes:
/// - Editable (Home): pass a [controller]; typing drives inline results.
/// - Read-only (Map pin overlay): pass [readOnly] `true` and an [onTap] that
///   routes back to the search screen.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hint,
    required this.colors,
    required this.theme,
    required this.clearSemanticLabel,
    this.controller,
    this.autofocus = false,
    this.readOnly = false,
    this.onTap,
  });

  /// Placeholder text.
  final String hint;

  /// ForUI colours.
  final FColors colors;

  /// ForUI theme (for typography).
  final FThemeData theme;

  /// Semantic label / tooltip for the clear button.
  final String clearSemanticLabel;

  /// Text controller. Required for editable use.
  final TextEditingController? controller;

  /// Whether to autofocus on mount.
  final bool autofocus;

  /// When `true`, the field shows no cursor and routes taps to [onTap].
  final bool readOnly;

  /// Called when the field is tapped (used by the read-only overlay).
  final VoidCallback? onTap;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late Animation<Color?> _borderColor;
  late final FocusNode _focusNode;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    widget.controller?.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rebuildBorderTween();
  }

  @override
  void didUpdateWidget(covariant SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.colors != widget.colors) _rebuildBorderTween();
  }

  void _rebuildBorderTween() {
    _borderColor = ColorTween(
      begin: widget.colors.border.withValues(alpha: 0.5),
      end: widget.colors.primary,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
  }

  void _onTextChanged() {
    final hasText = widget.controller?.text.isNotEmpty ?? false;
    if (hasText != _hasText) setState(() => _hasText = hasText);
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _animController.forward();
    } else {
      _animController.reverse();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _animController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = _buildField();
    // In read-only mode the field is really a button that routes to search, so
    // expose it as one to assistive tech.
    if (widget.readOnly) {
      return Semantics(button: true, label: widget.hint, child: field);
    }
    return field;
  }

  Widget _buildField() {
    final colors = widget.colors;
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, _) {
        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: colors.muted.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _borderColor.value ?? colors.border.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.search_rounded,
                  key: ValueKey(_focusNode.hasFocus),
                  size: 20,
                  color: _focusNode.hasFocus
                      ? colors.primary
                      : colors.mutedForeground,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  readOnly: widget.readOnly,
                  onTap: widget.onTap,
                  style: widget.theme.typography.body.sm.copyWith(
                    color: colors.foreground,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: widget.theme.typography.body.sm.copyWith(
                      color: colors.mutedForeground,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  cursorColor: colors.primary,
                  cursorWidth: 1.5,
                ),
              ),
              if (_hasText && !widget.readOnly)
                Semantics(
                  button: true,
                  label: widget.clearSemanticLabel,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      widget.controller?.clear();
                      _focusNode.requestFocus();
                    },
                    // 48dp hit target around the 18dp visual chip.
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: colors.mutedForeground.withValues(
                              alpha: 0.25,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 11,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(width: 14),
            ],
          ),
        );
      },
    );
  }
}
