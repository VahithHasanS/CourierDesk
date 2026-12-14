import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';

/// The page header every desktop workspace shares.
///
/// One hierarchy everywhere (DESIGN_SYSTEM_DESKTOP §2): a large page title,
/// a single muted summary line, the page actions on the right and an optional
/// toolbar row. The hairline under the header is what separates chrome from
/// the working surface, so screens never need to add their own divider.
class DesktopWorkspaceHeader extends StatelessWidget {
  const DesktopWorkspaceHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions = const [],
    this.toolbar,
    this.showDivider = true,
  });

  /// Page name, e.g. `Bills`. Rendered once, never repeated in the toolbar.
  final String title;

  /// One line of live context (counts, money). Ellipsised, never wrapped.
  final String subtitle;

  /// Page-level primary/secondary actions, right-aligned.
  final List<Widget> actions;

  /// Filters, tabs or segmented controls that belong to the page, below the
  /// title block and inside the same header surface.
  final Widget? toolbar;

  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        Space.xl,
        Space.lg,
        Space.xl,
        Space.md,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: context.palette.outlineSoft,
                  width: 1,
                ),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(width: Space.md),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: Space.xs),
                      actions[i],
                    ],
                  ],
                ),
              ],
            ],
          ),
          if (toolbar != null) ...[const SizedBox(height: Space.md), toolbar!],
        ],
      ),
    );
  }
}
