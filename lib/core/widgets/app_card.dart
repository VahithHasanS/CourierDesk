import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

/// The base surface used for every card in the app: one border, one radius,
/// tonal fill. Shadows are reserved for floating elements.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.md),
    this.onTap,
    this.gradient,
    this.borderColor,
    this.radius = Radii.xl,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? borderColor;
  final double radius;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final decoration = BoxDecoration(
      color: gradient == null ? theme.colorScheme.surfaceContainerLow : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? colors.outlineSoft),
    );

    final content = Padding(padding: padding, child: child);

    if (onTap == null) {
      return DecoratedBox(
        decoration: decoration,
        child: clip
            ? ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: content,
              )
            : content,
      );
    }

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: decoration,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: content,
          ),
        ),
      ),
    );
  }
}
