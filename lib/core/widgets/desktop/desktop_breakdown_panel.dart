import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
import '../../../core/utils/money.dart';

/// One slice of a [DesktopBreakdownPanel]: a method/category and its total.
class DesktopBreakdownEntry {
  const DesktopBreakdownEntry({required this.label, required this.amountPaise});

  final String label;
  final int amountPaise;
}

/// Compact visual breakdown for desktop tabs: each entry as label, share bar,
/// amount and percentage, in the same panel family as the stats strips.
///
/// Replaces the old one-line toolbar joins that ellipsised into unreadable
/// strings. Entries render in the order given (callers sort descending).
/// One semantics summary speaks the whole breakdown; rows are visual only.
class DesktopBreakdownPanel extends StatelessWidget {
  const DesktopBreakdownPanel({
    super.key,
    required this.title,
    required this.entries,
    this.margin,
    this.borderRadius,
    this.amountLabel,
  });

  final String title;
  final List<DesktopBreakdownEntry> entries;

  /// Panel margin; defaults to the standalone-strip inset. Pass
  /// [EdgeInsets.zero] when the panel sits inside another row/panel.
  final EdgeInsetsGeometry? margin;

  /// Corner radius; defaults to the strip radius. Cards that sit beside
  /// Reports panels pass the larger card radius so a row reads as one set.
  final double? borderRadius;

  /// Formats an entry amount (and the total). Defaults to money; count
  /// panels such as the shipments funnel pass their own formatter.
  final String Function(int amountPaise)? amountLabel;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final total = entries.fold<int>(0, (sum, e) => sum + e.amountPaise);

    String share(int amount) =>
        total == 0 ? '0%' : '${(amount * 100 / total).round()}%';
    String fmt(int amount) => amountLabel?.call(amount) ?? Money.format(amount);

    return Semantics(
      container: true,
      label:
          '$title: ${entries.map((e) => '${e.label} ${fmt(e.amountPaise)} (${share(e.amountPaise)})').join(', ')}',
      child: ExcludeSemantics(
        child: Container(
          margin:
              margin ??
              const EdgeInsets.fromLTRB(Space.sm, Space.md, Space.sm, 0),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          decoration: BoxDecoration(
            color: desktop.panelSurface,
            borderRadius: BorderRadius.circular(borderRadius ?? Radii.md),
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
                    fmt(total),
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
                        width: 104,
                        child: Text(
                          entry.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : entry.amountPaise / total,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(Radii.pill),
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      SizedBox(
                        width: 88,
                        child: Text(
                          fmt(entry.amountPaise),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 54,
                        child: Text(
                          share(entry.amountPaise),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          softWrap: false,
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
