import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Premium glass card with BackdropFilter blur.
/// Use for Room cards, Scene cards, stats surfaces — not for large device grids.
class GlassCard extends StatelessWidget {
  final Widget child;
  final Color? tintColor;
  final double tintOpacity;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;
  final Color? borderColor;
  final double borderWidth;
  final double blur;
  final EdgeInsetsGeometry? margin;

  const GlassCard({
    super.key,
    required this.child,
    this.tintColor,
    this.tintOpacity = 0.08,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.boxShadow,
    this.borderColor,
    this.borderWidth = 1,
    this.blur = 14,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(borderRadius);
    final tint = tintColor;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: br,
              color: tint != null
                  ? tint.withOpacity(tintOpacity)
                  : AppColors.glassBackground,
              border: Border.all(
                color: borderColor ??
                    (tint != null
                        ? tint.withOpacity(0.22)
                        : AppColors.glassBorder),
                width: borderWidth,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
