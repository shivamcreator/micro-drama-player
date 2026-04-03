import 'dart:ui';
import 'package:flutter/material.dart';
import 'shimmer_button.dart';

class PaywallOverlay extends StatefulWidget {
  final String episodeTitle;
  final VoidCallback onUnlock;
  final VoidCallback onDismiss;

  const PaywallOverlay({
    super.key,
    required this.episodeTitle,
    required this.onUnlock,
    required this.onDismiss,
  });

  @override
  State<PaywallOverlay> createState() => _PaywallOverlayState();
}

class _PaywallOverlayState extends State<PaywallOverlay>
    with TickerProviderStateMixin {
  late AnimationController _blurController;
  late AnimationController _cardController;
  late Animation<double> _blurAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _cardOpacity;

  @override
  void initState() {
    super.initState();

    _blurController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _blurAnimation = Tween<double>(begin: 0.0, end: 15.0).animate(
      CurvedAnimation(parent: _blurController, curve: Curves.easeOut),
    );

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Overshoot/bounce slide-up
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardController,
      curve: const _OvershootCurve(overshoot: 1.2),
    ));

    _cardOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    _blurController.forward();
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) _cardController.forward();
    });
  }

  @override
  void dispose() {
    _blurController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_blurController, _cardController]),
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Blur layer
            BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: _blurAnimation.value,
                sigmaY: _blurAnimation.value,
              ),
              child: Container(
                color: Colors.black.withValues(
                  alpha: 0.4 * _blurController.value,
                ),
              ),
            ),
            // Card
            Align(
              alignment: Alignment.bottomCenter,
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _cardOpacity,
                  child: _buildPaywallCard(context),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPaywallCard(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lock icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFF2D55).withValues(alpha: 0.2),
                    const Color(0xFFFF6B81).withValues(alpha: 0.1),
                  ],
                ),
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: Color(0xFFFF2D55),
                size: 28,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Continue Watching?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.episodeTitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Unlock this episode to keep watching',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 28),
            ShimmerButton(
              label: 'Unlock Episode',
              onPressed: widget.onUnlock,
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: widget.onDismiss,
              child: Text(
                'Maybe Later',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OvershootCurve extends Curve {
  final double overshoot;
  const _OvershootCurve({this.overshoot = 1.5});

  @override
  double transformInternal(double t) {
    t -= 1.0;
    return t * t * ((overshoot + 1) * t + overshoot) + 1.0;
  }
}
