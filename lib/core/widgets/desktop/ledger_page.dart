import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';

/// Ledger-book page furniture for the standalone desktop redesign
/// (2026-12-26). Mobile never uses these widgets: desktop pages are
/// printed sheets on a desk surface, not stacks of mobile cards.
///
/// - [LedgerSheet] — the paper page: sheet surface, hairline rule border,
///   gentle radius, generous inner padding.
/// - [LedgerSectionHeading] — small-caps heading over a rule, the printed
///   register's section marker.
/// - [LedgerTotalsRow] — statement-style label/value line with the total
///   variant ruled above and emphasised; money stays tabular.
class LedgerSheet extends StatelessWidget {
  const LedgerSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.xl),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final desktop = DesktopTheme.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: desktop.sheetSurface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: desktop.ruleColor),
      ),
      child: child,
    );
  }
}

/// Section heading inside a ledger sheet: tracked small caps, optional
/// trailing action, and a hairline rule underneath.
class LedgerSectionHeading extends StatelessWidget {
  const LedgerSectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: Space.md),
              trailing!,
            ],
          ],
        ),
        const SizedBox(height: Space.xs),
        Divider(height: 1, thickness: 1, color: desktop.ruleColor),
      ],
    );
  }
}

/// One line of a printed totals block. [total] draws the heavier rule
/// above the row and sets the value in semibold tabular figures.
class LedgerTotalsRow extends StatelessWidget {
  const LedgerTotalsRow({
    super.key,
    required this.label,
    required this.value,
    this.total = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool total;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: total ? Space.xs : Space.xxs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (total
                          ? theme.textTheme.bodyMedium
                          : theme.textTheme.bodySmall)
                      ?.copyWith(
                        color: total
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                        fontWeight: total ? FontWeight.w700 : FontWeight.w500,
                      ),
            ),
          ),
          const SizedBox(width: Space.md),
          Text(
            value,
            style:
                (total ? theme.textTheme.titleSmall : theme.textTheme.bodySmall)
                    ?.copyWith(
                      color: valueColor ?? scheme.onSurface,
                      fontWeight: total ? FontWeight.w700 : FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
          ),
        ],
      ),
    );
    if (!total) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(height: 1, thickness: 1.5, color: desktop.ruleColor),
        row,
      ],
    );
  }
}
