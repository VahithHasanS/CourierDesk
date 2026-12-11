import 'package:flutter/material.dart';

import '../utils/money.dart';

/// Money text with tabular figures so columns line up and counters do not
/// jitter. Always renders paise as INR.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.paise, {
    super.key,
    this.style,
    this.color,
    this.signed = false,
    this.decimals = false,
    this.compact = false,
    this.maxLines = 1,
  });

  final int paise;
  final TextStyle? style;
  final Color? color;
  final bool signed;
  final bool decimals;
  final bool compact;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.titleLarge;
    return Text(
      signed
          ? Money.formatSigned(paise)
          : Money.format(paise, decimals: decimals, compact: compact),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: base?.copyWith(
        color: color ?? style?.color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
