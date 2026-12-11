import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../demo/models.dart';

/// Deterministic initials avatar. Uses a tint from the current palette so it
/// belongs to the theme instead of fighting it.
class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.customer,
  });

  final String name;
  final double size;
  final Customer? customer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final initials = customer?.initials ?? _initialsOf(name);
    final accents = [
      scheme.primary,
      scheme.tertiary,
      context.palette.info,
      context.palette.success,
      context.palette.warning,
    ];
    final accent = accents[name.hashCode.abs() % accents.length];

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Text(
        initials,
        style: theme.textTheme.titleMedium?.copyWith(
          color: accent,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
          height: 1,
        ),
      ),
    );
  }

  String _initialsOf(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.substring(0, 1);
    if (parts.length == 1) return first.toUpperCase();
    return '$first${parts.last.substring(0, 1)}'.toUpperCase();
  }
}
