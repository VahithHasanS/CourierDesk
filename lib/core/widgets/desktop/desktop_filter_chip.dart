import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';

/// The one filter chip desktop toolbars use.
///
/// Two jobs beyond looking right:
///
/// * **It shrink-wraps.** A `Container(alignment:)` inside a `Wrap` expands to
///   the full run width, which turned every filter row into stacked full-width
///   bars. This chip aligns its label with a factor-driven `Align`, so it is
///   always exactly as wide as its text.
/// * **It matches its neighbours.** Height comes from
///   [DesktopTheme.controlHeight] — the same token as buttons, the search
///   field and segmented controls — so a toolbar reads as one row of one
///   component family instead of mixed strip sizes.
///
/// Selection is signalled by weight and border as well as colour (never colour
/// alone), and the chip is reachable with Tab/Enter/Space.
class DesktopFilterChip extends StatelessWidget {
  const DesktopFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tooltip,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? tooltip;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final height = desktop.controlHeight;

    final chip = Focus(
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          onTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        button: true,
        selected: selected,
        label: semanticLabel ?? label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.pill),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer.withValues(alpha: 0.7)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.pill),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm),
              child: SizedBox(
                height: height,
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  // The label is announced once by the Semantics above; the
                  // visible text must not add a second copy to the node.
                  child: ExcludeSemantics(
                    child: Text(
                      label,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return chip;
    return Tooltip(message: tooltip!, child: chip);
  }
}
