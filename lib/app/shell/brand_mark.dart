import 'package:flutter/material.dart';

/// The CourierDesk mark: a parcel/receipt hybrid with a forward notch.
/// Drawn with shapes so it stays crisp at any size and needs no asset.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36, this.showGlow = false});

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            Color.lerp(scheme.primary, Colors.black, 0.3)!,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.35),
                  blurRadius: size * 0.6,
                  offset: Offset(0, size * 0.15),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.local_shipping_rounded,
            size: size * 0.5,
            color: scheme.onPrimary,
          ),
          Positioned(
            right: size * 0.18,
            top: size * 0.18,
            child: Container(
              width: size * 0.18,
              height: size * 0.18,
              decoration: BoxDecoration(
                color: scheme.onPrimary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: size * 0.11,
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
