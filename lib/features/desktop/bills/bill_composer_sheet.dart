import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/models.dart';
import '../../bills/presentation/bill_composer_screen.dart';

/// Opens the bill composer as a right-side desktop sheet.
///
/// 560–760 px wide (45 % of the window, clamped), full height, radius on the
/// leading edge only, over a dismissible barrier. The composer itself is the
/// same widget mobile uses, in `embedded` mode (keyboard save, dirty-close
/// confirmation, per-kind drafts).
Future<void> showBillComposerSheet(
  BuildContext context, {
  Bill? bill,
  BillKind kind = BillKind.small,
  int minQuantity = 1,
}) {
  final windowWidth = MediaQuery.sizeOf(context).width;
  final sheetWidth = (windowWidth * 0.45).clamp(560.0, 760.0);

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close bill form',
    barrierColor: Colors.black.withValues(alpha: 0.4),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: sheetWidth,
          height: double.infinity,
          child: Material(
            elevation: 8,
            clipBehavior: Clip.antiAlias,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(Radii.lg),
            ),
            child: BillComposerScreen(
              kind: kind,
              bill: bill,
              minQuantity: minQuantity,
              embedded: true,
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
