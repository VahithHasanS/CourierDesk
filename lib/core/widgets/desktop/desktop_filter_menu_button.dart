import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';

/// Compact filter button that opens a menu; an active filter can be cleared
/// from its trailing ×.
///
/// The one menu-button filter every desktop toolbar uses (Bills date/source/
/// payment, Customers booked-in range, …), so filter controls read as one
/// family next to the search field and chips: `controlHeight` tall, sunken
/// when idle, primary-tinted with a w700 label when active.
class DesktopFilterMenuButton extends StatelessWidget {
  const DesktopFilterMenuButton({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onSelected,
    required this.items,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final bool active;
  final ValueChanged<String> onSelected;

  /// `(value, text, icon?)` triples shown in the popup menu.
  final List<(String, String, IconData?)> items;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    return PopupMenuButton<String>(
      tooltip: label,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final (value, text, itemIcon) in items)
          PopupMenuItem(
            value: value,
            child: Row(
              children: [
                if (itemIcon != null) ...[
                  Icon(itemIcon, size: 16),
                  const SizedBox(width: Space.xs),
                ],
                Text(text),
              ],
            ),
          ),
      ],
      child: Container(
        height: desktop.controlHeight,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        decoration: BoxDecoration(
          color: active
              ? scheme.primaryContainer.withValues(alpha: 0.6)
              : desktop.panelSurface,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(
            color: active ? scheme.primary : desktop.panelBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (active && onClear != null)
              InkWell(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.close_rounded, size: 14),
                ),
              )
            else
              const Icon(Icons.arrow_drop_down_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}
