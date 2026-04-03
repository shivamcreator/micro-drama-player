import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoProgressBar extends StatefulWidget {
  final VideoPlayerController controller;
  final bool isScrubbing;
  final ValueChanged<bool> onScrubbingChanged;
  final ValueChanged<Duration> onSeek;

  const VideoProgressBar({
    super.key,
    required this.controller,
    required this.isScrubbing,
    required this.onScrubbingChanged,
    required this.onSeek,
  });

  @override
  State<VideoProgressBar> createState() => _VideoProgressBarState();
}

class _VideoProgressBarState extends State<VideoProgressBar>
    with SingleTickerProviderStateMixin {
  double? _dragPosition;
  late AnimationController _expandController;
  late Animation<double> _heightAnimation;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _heightAnimation = Tween<double>(begin: 3.0, end: 16.0).animate(
      CurvedAnimation(parent: _expandController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isScrubbing && _dragPosition != null)
          _buildTimePreview(context),
        GestureDetector(
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: (details) =>
              _onDragUpdate(details, context),
          onHorizontalDragEnd: _onDragEnd,
          child: AnimatedBuilder(
            animation: widget.controller,
            builder: (context, child) {
              return AnimatedBuilder(
                animation: _heightAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(
                      MediaQuery.of(context).size.width,
                      _heightAnimation.value + 20,
                    ),
                    painter: _ProgressBarPainter(
                      progress: _currentProgress,
                      buffered: _bufferedProgress,
                      barHeight: _heightAnimation.value,
                      isScrubbing: widget.isScrubbing,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimePreview(BuildContext context) {
    final totalDuration = widget.controller.value.duration;
    final currentPos = Duration(
      milliseconds: ((_dragPosition ?? 0) * totalDuration.inMilliseconds).round(),
    );
    final screenWidth = MediaQuery.of(context).size.width;
    final previewX = (_dragPosition ?? 0) * screenWidth;

    return Align(
      alignment: Alignment.bottomLeft,
      child: Transform.translate(
        offset: Offset(
          (previewX - 45).clamp(8.0, screenWidth - 98.0),
          0,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            '${_formatDuration(currentPos)} / ${_formatDuration(totalDuration)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  double get _currentProgress {
    if (_dragPosition != null) return _dragPosition!;
    final value = widget.controller.value;
    if (!value.isInitialized || value.duration == Duration.zero) return 0.0;
    return value.position.inMilliseconds / value.duration.inMilliseconds;
  }

  double get _bufferedProgress {
    final value = widget.controller.value;
    if (!value.isInitialized || value.duration == Duration.zero) return 0.0;
    if (value.buffered.isEmpty) return 0.0;
    return value.buffered.last.end.inMilliseconds /
        value.duration.inMilliseconds;
  }

  void _onDragStart(DragStartDetails details) {
    widget.onScrubbingChanged(true);
    _expandController.forward();
    widget.controller.pause();
  }

  void _onDragUpdate(DragUpdateDetails details, BuildContext context) {
    final box = context.findRenderObject() as RenderBox;
    final width = box.size.width;
    final localX = details.localPosition.dx.clamp(0.0, width);
    setState(() {
      _dragPosition = localX / width;
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_dragPosition != null) {
      final duration = widget.controller.value.duration;
      final seekTo = Duration(
        milliseconds: (_dragPosition! * duration.inMilliseconds).round(),
      );
      widget.onSeek(seekTo);
    }
    _expandController.reverse();
    widget.onScrubbingChanged(false);
    setState(() {
      _dragPosition = null;
    });
  }
}

class _ProgressBarPainter extends CustomPainter {
  final double progress;
  final double buffered;
  final double barHeight;
  final bool isScrubbing;

  _ProgressBarPainter({
    required this.progress,
    required this.buffered,
    required this.barHeight,
    required this.isScrubbing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final yCenter = size.height - barHeight / 2;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, yCenter - barHeight / 2, size.width, barHeight),
      Radius.circular(barHeight / 2),
    );

    // Track background
    canvas.drawRRect(
      barRect,
      Paint()..color = Colors.white.withValues(alpha: 0.15),
    );

    // Buffered progress
    if (buffered > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            0,
            yCenter - barHeight / 2,
            size.width * buffered.clamp(0.0, 1.0),
            barHeight,
          ),
          Radius.circular(barHeight / 2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.25),
      );
    }

    // Played progress
    final progressWidth = size.width * progress.clamp(0.0, 1.0);
    if (progressWidth > 0) {
      final progressPaint = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF2D55), Color(0xFFFF6B81)],
        ).createShader(
          Rect.fromLTWH(0, yCenter - barHeight / 2, progressWidth, barHeight),
        );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
              0, yCenter - barHeight / 2, progressWidth, barHeight),
          Radius.circular(barHeight / 2),
        ),
        progressPaint,
      );
    }

    // Thumb indicator
    if (isScrubbing) {
      final thumbRadius = barHeight * 0.9;
      canvas.drawCircle(
        Offset(progressWidth.clamp(thumbRadius, size.width - thumbRadius),
            yCenter),
        thumbRadius,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset(progressWidth.clamp(thumbRadius, size.width - thumbRadius),
            yCenter),
        thumbRadius + 1,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressBarPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.buffered != buffered ||
        oldDelegate.barHeight != barHeight ||
        oldDelegate.isScrubbing != isScrubbing;
  }
}
