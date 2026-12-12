import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../utils/haptics.dart';

/// Two-option List/Grid switch used by the Bills and Customers screens.
/// The sliding highlight animates between segments; the choice itself is
/// remembered per screen by the caller (SharedPreferences).
class ViewModeToggle extends StatelessWidget {
  const ViewModeToggle({
    super.key,
    required this.grid,
    required this.onChanged,
  });

  final bool grid;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.sunkenSurface,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: colors.outlineSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment(
            context,
            icon: Icons.view_list_rounded,
            selected: !grid,
            tooltip: 'List view',
            onTap: () {
              Haptics.tap();
              onChanged(false);
            },
          ),
          _segment(
            context,
            icon: Icons.grid_view_rounded,
            selected: grid,
            tooltip: 'Grid view',
            onTap: () {
              Haptics.tap();
              onChanged(true);
            },
          ),
        ],
      ),
    );
  }

  Widget _segment(
    BuildContext context, {
    required IconData icon,
    required bool selected,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.pill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
          child: Icon(
            icon,
            size: 18,
            color: selected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
