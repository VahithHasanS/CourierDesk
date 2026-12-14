import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
import '../../../core/utils/money.dart';

/// One slice of a [MoneyBreakdownPanel]: a method/category and its total.
class MoneyBreakdownEntry {
  const MoneyBreakdownEntry({required this.label, required this.amountPaise});

  final String label;
  final int amountPaise;
}

/// Compact visual breakdown for Money tabs: each entry as label, share bar,
/// amount and percentage, in the same panel family as the stats strips.
///
/// Replaces the old one-line toolbar joins that ellipsised into unreadable
/// strings. Entries render in the order given (callers sort descending).
/// One semantics summary speaks the whole breakdown; rows are visual only.
class MoneyBreakdownPanel extends StatelessWidget {
  const MoneyBreakdownPanel({
    super.key,
    required this.title,
    required this.entries,
  });

  final String title;
  final List<MoneyBreakdownEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final total = entries.fold<int>(0, (sum, e) => sum + e.amountPaise);

    String share(int amount) =>
        total == 0 ? '0%' : '${(amount * 100 / total).round()}%';

    return Semantics(
      container: true,
      label:
          '$title: ${entries.map((e) => '${e.label} ${Money.format(e.amountPaise)} (${share(e.amountPaise)})').join(', ')}',
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.fromLTRB(Space.sm, Space.md, Space.sm, 0),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          decoration: BoxDecoration(
            color: desktop.panelSurface,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: desktop.panelBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    Money.format(total),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              for (final entry in entries)
                Padding(
                  padding: const EdgeInsets.only(top: Space.xxs),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 140,
                        child: Text(
                          entry.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : entry.amountPaise / total,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(Radii.pill),
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      SizedBox(
                        width: 110,
                        child: Text(
                          Money.format(entry.amountPaise),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          share(entry.amountPaise),
                          textAlign: TextAlign.right,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
