import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Gradient mesh background with ambient color blobs.
/// Wrap screens in this to give BackdropFilter widgets a visible layer to blur.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: AppColors.bg),
        // Purple blob — top right
        Positioned(
          top: -80,
          right: -60,
          child: IgnorePointer(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.purple.withOpacity(0.20),
                    AppColors.purple.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Cyan blob — middle left
        Positioned(
          top: 240,
          left: -80,
          child: IgnorePointer(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withOpacity(0.14),
                    AppColors.accent.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Pink blob — lower right
        Positioned(
          bottom: 120,
          right: -50,
          child: IgnorePointer(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFEC4899).withOpacity(0.11),
                    const Color(0xFFEC4899).withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
