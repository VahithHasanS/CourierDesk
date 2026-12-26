import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';
import '../../theme/desktop_theme.dart';
import '../brand_mark.dart';
import 'desktop_destination.dart';

/// Left navigation rail of the desktop shell.
///
/// Two modes, chosen by width (and text scale, so labels never clip):
///
/// - **extended** (236 px, ≥ 1400 px window): brand, group labels, icon +
///   label rows, sync status with text.
/// - **compact** (72 px): brand, icon-only rows with tooltips, sync dot.
///
/// Selection is a filled pill with a leading accent bar; focus is a ring, so
/// keyboard users always see where they are.
class DesktopRail extends StatelessWidget {
  const DesktopRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
    this.badges = const {},
    this.syncIndicator,
    this.brandSubtitle = 'PC-4 · Namakkal',
    this.onBrandTap,
  });

  final List<DesktopDestination> destinations;

  /// Index into [destinations], or -1 for none.
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;

  /// Small count/text badges keyed by destination id.
  final Map<String, String> badges;

  /// Sync state widget shown at the bottom; the shell supplies it so the rail
  /// stays presentation-only.
  final Widget? syncIndicator;

  final String brandSubtitle;
  final VoidCallback? onBrandTap;

  /// Extended mode needs room for labels *and* a readable text scale.
  static bool shouldExtend(double windowWidth, double textScale) =>
      windowWidth >= DesktopSizes.railExtendedBreakpoint &&
      textScale <= DesktopSizes.railMaxTextScale;

  @override
  Widget build(BuildContext context) {
    final width = extended
        ? DesktopSizes.railExtended
        : DesktopSizes.railCompact;

    // Group in enum order, skipping empty groups so the rail never shows a
    // label with nothing under it.
    final groups = <DesktopDestinationGroup, List<int>>{};
    for (var i = 0; i < destinations.length; i++) {
      groups.putIfAbsent(destinations[i].group, () => []).add(i);
    }

    final rail = DesktopTheme.of(context);
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: rail.railSurface,
        border: Border(right: BorderSide(color: rail.railBorder)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            rail.railSurface,
            Color.alphaBlend(
              Colors.black.withValues(alpha: 0.22),
              rail.railSurface,
            ),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Brand(
              extended: extended,
              subtitle: brandSubtitle,
              onTap: onBrandTap,
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: extended ? Space.md : Space.sm,
              ),
              child: Divider(
                height: 1,
                color: DesktopTheme.of(context).railBorder,
              ),
            ),
            const SizedBox(height: Space.xs),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  extended ? Space.sm : Space.xs,
                  Space.xs,
                  extended ? Space.sm : Space.xs,
                  Space.sm,
                ),
                children: [
                  for (final (groupIndex, entry) in groups.entries.indexed) ...[
                    if (extended)
                      _GroupLabel(label: entry.key.label)
                    else if (groupIndex > 0)
                      const _GroupSeparator(),
                    for (final index in entry.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: _RailItem(
                          destination: destinations[index],
                          selected: index == selectedIndex,
                          extended: extended,
                          badge: badges[destinations[index].id],
                          onTap: () => onSelected(index),
                        ),
                      ),
                    SizedBox(height: extended ? Space.sm : Space.xs),
                  ],
                ],
              ),
            ),
            if (syncIndicator != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  extended ? Space.sm : Space.xs,
                  0,
                  extended ? Space.sm : Space.xs,
                  Space.sm,
                ),
                child: syncIndicator,
              ),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended, required this.subtitle, this.onTap});

  final bool extended;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mark = BrandMark(size: extended ? 34 : 32);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        extended ? Space.md : Space.xs,
        Space.md,
        extended ? Space.md : Space.xs,
        Space.sm,
      ),
      child: Tooltip(
        message: extended ? '' : 'CourierDesk',
        child: Semantics(
          button: onTap != null,
          label: 'CourierDesk',
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Radii.md),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: extended
                  ? Row(
                      children: [
                        mark,
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'CourierDesk',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: DesktopTheme.of(context).railMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Center(child: mark),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.sm,
        Space.sm,
        Space.sm,
        Space.xxs,
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: DesktopTheme.of(context).railMuted,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Divider(
              height: 1,
              color: DesktopTheme.of(context).railBorder,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact-mode substitute for a group label: a hairline with breathing room.
class _GroupSeparator extends StatelessWidget {
  const _GroupSeparator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs, horizontal: 10),
      child: Container(height: 1, color: DesktopTheme.of(context).railBorder),
    );
  }
}

class _RailItem extends StatefulWidget {
  const _RailItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
    this.badge,
  });

  final DesktopDestination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;
  final String? badge;

  @override
  State<_RailItem> createState() => _RailItemState();
}

class _RailItemState extends State<_RailItem> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rail = DesktopTheme.of(context);
    final selected = widget.selected;
    final foreground = selected
        ? rail.railSelectedForeground
        : rail.railForeground;
    final icon = Icon(
      selected ? widget.destination.selectedIcon : widget.destination.icon,
      size: 20,
      color: foreground,
    );

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          width: 3,
          height: 0,
          decoration: const BoxDecoration(color: Colors.transparent),
        ),
        SizedBox(width: widget.extended ? Space.sm : Space.xs),
        icon,
        if (widget.extended) ...[
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              widget.destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: foreground,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: selected ? -0.1 : 0,
              ),
            ),
          ),
          if (widget.badge != null) _Badge(text: widget.badge!),
        ] else if (widget.badge != null) ...[
          const SizedBox(width: 4),
          _Badge(text: widget.badge!),
        ],
      ],
    );

    final item = Semantics(
      button: true,
      selected: selected,
      label: widget.destination.label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? rail.railSelectedSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.18)
                : Colors.transparent,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.sm),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onFocusChange: (focused) => setState(() => _focused = focused),
            hoverColor: Colors.white.withValues(alpha: 0.07),
            focusColor: Colors.transparent,
            child: Container(
              height: 42,
              padding: widget.extended
                  ? const EdgeInsets.only(right: Space.sm)
                  : null,
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.sm),
                border: _focused
                    ? Border.all(color: Colors.white, width: 2)
                    : null,
              ),
              child: widget.extended ? row : Center(child: row),
            ),
          ),
        ),
      ),
    );

    if (widget.extended) return item;
    return Tooltip(message: widget.destination.label, child: item);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: scheme.error,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        text,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: scheme.onError,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
