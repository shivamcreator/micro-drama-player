import 'dart:math' as math;
import 'package:flutter/material.dart';

class ShimmerButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const ShimmerButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  State<ShimmerButton> createState() => _ShimmerButtonState();
}

class _ShimmerButtonState extends State<ShimmerButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFFFF2D55), Color(0xFFFF6B81)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF2D55).withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CustomPaint(
                painter: _ShimmerSweepPainter(
                  progress: _controller.value,
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_open_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ShimmerSweepPainter extends CustomPainter {
  final double progress;

  _ShimmerSweepPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Sweep happens in the first 35% of the 3s cycle (~1s sweep, ~2s pause)
    final sweepT = (progress / 0.35).clamp(0.0, 1.0);
    if (sweepT <= 0.0 || sweepT >= 1.0) return;

    // Ease-in-out for natural light sweep
    final eased = _easeInOutCubic(sweepT);

    final bandWidth = size.width * 0.45;
    final totalTravel = size.width + bandWidth;
    final centerX = -bandWidth / 2 + totalTravel * eased;

    // Skewed shimmer band (angled ~20°)
    final skew = size.height * 0.3;

    final path = Path()
      ..moveTo(centerX - bandWidth / 2 + skew, 0)
      ..lineTo(centerX + bandWidth / 2 + skew, 0)
      ..lineTo(centerX + bandWidth / 2 - skew, size.height)
      ..lineTo(centerX - bandWidth / 2 - skew, size.height)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.40),
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(Rect.fromLTWH(
        centerX - bandWidth / 2,
        0,
        bandWidth,
        size.height,
      ));

    canvas.drawPath(path, paint);
  }

  double _easeInOutCubic(double t) {
    return t < 0.5
        ? 4 * t * t * t
        : 1 - math.pow(-2 * t + 2, 3) / 2;
  }

  @override
  bool shouldRepaint(covariant _ShimmerSweepPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
