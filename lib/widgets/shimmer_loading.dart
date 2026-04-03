import 'package:flutter/material.dart';

class ShimmerLoading extends StatefulWidget {
  const ShimmerLoading({super.key});

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          color: const Color(0xFF0A0A0A),
          child: Stack(
            children: [
              _buildShimmerGradient(),
              _buildGhostUI(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmerGradient() {
    return Positioned.fill(
      child: ShaderMask(
        shaderCallback: (bounds) {
          return LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: const [
              Colors.transparent,
              Color(0x33FFFFFF),
              Colors.transparent,
            ],
            stops: [
              _controller.value - 0.3,
              _controller.value,
              _controller.value + 0.3,
            ],
          ).createShader(bounds);
        },
        blendMode: BlendMode.srcATop,
        child: Container(
          color: const Color(0xFF1A1A2E),
        ),
      ),
    );
  }

  Widget _buildGhostUI() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          // Ghost play button center
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                size: 36,
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
          ),
          const Spacer(),
          // Ghost title
          _shimmerBar(width: 180, height: 20),
          const SizedBox(height: 10),
          _shimmerBar(width: 120, height: 14),
          const SizedBox(height: 24),
          // Ghost action buttons on the right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBar(width: 200, height: 12),
                  const SizedBox(height: 8),
                  _shimmerBar(width: 140, height: 12),
                ],
              ),
              Column(
                children: [
                  _shimmerCircle(40),
                  const SizedBox(height: 20),
                  _shimmerCircle(40),
                  const SizedBox(height: 20),
                  _shimmerCircle(40),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Ghost progress bar
          _shimmerBar(width: double.infinity, height: 3),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _shimmerBar({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  Widget _shimmerCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
      ),
    );
  }
}
