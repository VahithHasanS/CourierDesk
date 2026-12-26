import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';

/// One figure in a [DesktopStatsStrip]: a value over a muted label.
///
/// [valueColor] is an accent only (e.g. danger for a non-zero due) — the
/// label and value always carry the meaning on their own.
class DesktopStatCellData {
  const DesktopStatCellData({
    required this.label,
    required this.value,
    this.valueColor,
    this.highlight = false,
  });

  final String label;
  final String value;
  final Color? valueColor;

  /// Soft danger tint behind the cell (e.g. open complaints) — the label
  /// and value still carry the meaning without colour.
  final bool highlight;
}

/// A quiet divided row of headline figures above a desktop grid.
///
/// One component family for every workspace strip (Bills, Customers,
/// Complaints, Shipments): panel surface + hairline border + `Radii.md`,
/// value over label per cell, tabular figures, cells scale down inside
/// their column so nothing overflows at 900 px or text scale 2.0.
///
/// [semanticsLabel] is the single spoken summary; the visible cells are
/// excluded from semantics so a screen reader hears the figures once.
class DesktopStatsStrip extends StatelessWidget {
  const DesktopStatsStrip({
    super.key,
    required this.cells,
    required this.semanticsLabel,
    this.cardStyle = false,
  });

  final List<DesktopStatCellData> cells;
  final String semanticsLabel;

  /// Individual KPI cards instead of one divided panel (concept language
  /// for Customers/Money). Default keeps the divided strip (Bills etc.).
  final bool cardStyle;

  @override
  Widget build(BuildContext context) {
    final desktop = DesktopTheme.of(context);
    final cellsRow = Row(
      children: [
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0 && !cardStyle)
            VerticalDivider(
              width: Space.lg,
              thickness: 1,
              color: desktop.panelBorder,
            ),
          if (i > 0 && cardStyle) const SizedBox(width: Space.sm),
          Expanded(
            child: _StatCell(cell: cells[i], cardStyle: cardStyle),
          ),
        ],
      ],
    );
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: cardStyle
            ? Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.sm,
                  Space.md,
                  Space.sm,
                  Space.xs,
                ),
                child: cellsRow,
              )
            : Container(
                margin: const EdgeInsets.fromLTRB(
                  Space.sm,
                  Space.md,
                  Space.sm,
                  Space.xs,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.md,
                  vertical: Space.sm,
                ),
                decoration: BoxDecoration(
                  color: desktop.panelSurface,
                  borderRadius: BorderRadius.circular(Radii.md),
                  border: Border.all(color: desktop.panelBorder),
                ),
                child: cellsRow,
              ),
      ),
    );
  }
}

/// One figure: value over a muted label, scaling down inside its column.
class _StatCell extends StatelessWidget {
  const _StatCell({required this.cell, this.cardStyle = false});

  final DesktopStatCellData cell;
  final bool cardStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final content = FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            cell.value,
            maxLines: 1,
            style: theme.textTheme.titleSmall?.copyWith(
              color: cell.valueColor ?? scheme.onSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            cell.label,
            maxLines: 1,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    if (!cardStyle && !cell.highlight) return content;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.sm,
      ),
      decoration: BoxDecoration(
        color: cell.highlight
            ? context.palette.dangerSurface
            : desktop.panelSurface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(
          color: cell.highlight
              ? context.palette.danger.withValues(alpha: 0.25)
              : desktop.panelBorder,
        ),
      ),
      child: Center(child: content),
    );
  }
}
