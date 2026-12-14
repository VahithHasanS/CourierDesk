import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';

/// The compact search field desktop workspaces share.
///
/// One width, height and focus treatment everywhere: a sunken surface, a
/// leading search glyph and a clear button that only appears with text. The
/// full input theme (focus ring, error states) comes from the app theme, so
/// accessibility fixes land in one place.
class DesktopSearchField extends StatelessWidget {
  const DesktopSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
    this.width = 260,
    this.focusNode,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final double width;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);

    return SizedBox(
      width: width,
      height: desktop.controlHeight,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        onChanged: onChanged,
        style: theme.textTheme.bodySmall,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
          ),
          isDense: true,
          filled: true,
          fillColor: context.palette.sunkenSurface,
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.sm),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 17,
            color: scheme.onSurfaceVariant,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 32),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  iconSize: 15,
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                ),
          suffixIconConstraints: const BoxConstraints(minWidth: 28),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Radii.md),
            borderSide: BorderSide(color: context.palette.outlineSoft),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Radii.md),
            borderSide: BorderSide(color: context.palette.outlineSoft),
          ),
        ),
      ),
    );
  }
}
