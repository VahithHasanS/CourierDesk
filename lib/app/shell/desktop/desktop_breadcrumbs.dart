import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';

/// One breadcrumb segment.
@immutable
class DesktopCrumb {
  const DesktopCrumb(this.label, {this.location});

  final String label;

  /// Tappable target; the last crumb is never interactive.
  final String? location;

  @override
  bool operator ==(Object other) =>
      other is DesktopCrumb &&
      other.label == label &&
      other.location == location;

  @override
  int get hashCode => Object.hash(label, location);
}

/// Human labels for the routes the shell can show in a breadcrumb.
///
/// Unknown segments fall back to the raw segment, so a deep link never renders
/// an empty trail.
const Map<String, String> kDesktopRouteLabels = {
  'home': 'Home',
  'bills': 'Bills',
  'new': 'New bill',
  'customers': 'Customers',
  'money': 'Money',
  'more': 'More',
  'reports': 'Reports',
  'complaints': 'Complaints',
  'shipments': 'Shipments',
  'settings': 'Settings',
  'appearance': 'Appearance',
  'business': 'Business profile',
  'cloud-sync': 'Cloud sync',
  'data': 'Backup and import',
  'notifications': 'Reminders',
  'about': 'About',
};

/// Builds the crumb trail for a location.
///
/// `/more/reports` becomes More → Reports. Bill/customer ids are kept but
/// shortened by the renderer, not here, so the full value stays available.
List<DesktopCrumb> desktopCrumbsFor(String location) {
  final segments = location
      .split('?')
      .first
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .toList();
  if (segments.isEmpty) return const [DesktopCrumb('Home')];

  final crumbs = <DesktopCrumb>[];
  final buffer = StringBuffer();
  for (var i = 0; i < segments.length; i++) {
    final segment = segments[i];
    buffer.write('/$segment');
    crumbs.add(
      DesktopCrumb(
        kDesktopRouteLabels[segment] ?? segment,
        // The last crumb is the current page: not a link.
        location: i == segments.length - 1 ? null : buffer.toString(),
      ),
    );
  }
  return crumbs;
}

/// Breadcrumb trail for the desktop top bar.
///
/// The first crumb truncates; the last one is always fully visible so the user
/// knows where they are even in a 900 px window.
class DesktopBreadcrumbs extends StatelessWidget {
  const DesktopBreadcrumbs({super.key, required this.crumbs, this.onSelected});

  final List<DesktopCrumb> crumbs;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (crumbs.isEmpty) return const SizedBox.shrink();

    final style = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );
    final currentStyle = style?.copyWith(
      color: scheme.onSurface,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.1,
    );

    final children = <Widget>[];
    for (var i = 0; i < crumbs.length; i++) {
      final crumb = crumbs[i];
      final last = i == crumbs.length - 1;
      if (i > 0) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 15,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
            ),
          ),
        );
      }
      final text = Text(
        crumb.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: last ? currentStyle : style,
      );
      if (crumb.location != null && onSelected != null) {
        children.add(
          Flexible(
            flex: last ? 1 : 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onSelected!(crumb.location!),
                borderRadius: BorderRadius.circular(Radii.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: text,
                ),
              ),
            ),
          ),
        );
      } else {
        children.add(
          Flexible(
            flex: last ? 2 : 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: last
                  ? BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(Radii.sm),
                      border: Border.all(color: context.palette.outlineSoft),
                    )
                  : null,
              child: text,
            ),
          ),
        );
      }
    }

    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }
}
