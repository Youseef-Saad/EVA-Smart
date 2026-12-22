import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

// 3D EVA orb — radial gradient sphere with specular highlight + pulsing glow.
class EvaOrb extends StatefulWidget {
  final double size;
  final bool animate;

  const EvaOrb({
    super.key,
    this.size = 80,
    this.animate = true,
  });

  @override
  State<EvaOrb> createState() => _EvaOrbState();
}

class _EvaOrbState extends State<EvaOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.animate) _ctrl.repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) return _buildOrb(0.0);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => _buildOrb(_ctrl.value),
    );
  }

  Widget _buildOrb(double t) {
    final s = widget.size;

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Pulsing outer glow
          if (widget.animate)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.18 + t * 0.28),
                      blurRadius: s * 0.55,
                      spreadRadius: s * 0.04 * t,
                    ),
                  ],
                ),
              ),
            ),
          // Sphere — radial gradient matching the standalone mockup's orb
          Container(
            width: s,
            height: s,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment(-0.38, -0.44),
                radius: 1.15,
                colors: [
                  Color(0xFFB9E0FF), // bright highlight
                  Color(0xFF5EB6FF), // soft blue
                  Color(0xFF2A7ED1), // mid deep blue
                  Color(0xFF0D3A6F), // dark navy
                  Color(0xFF06182F), // deep shadow
                ],
                stops: [0.0, 0.22, 0.55, 0.85, 1.0],
              ),
            ),
          ),
          // Specular highlight at top-left (the "glint" that makes it look 3D)
          Positioned(
            left: s * 0.12,
            top: s * 0.09,
            child: Container(
              width: s * 0.32,
              height: s * 0.22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s * 0.15),
                gradient: const RadialGradient(
                  colors: [Color(0x99FFFFFF), Color(0x00FFFFFF)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
