import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/video_item.dart';
import 'heart_animation.dart';
import 'paywall_overlay.dart';
import 'shimmer_loading.dart';
import 'video_overlay_ui.dart';
import 'video_progress_bar.dart';

class VideoPlayerCard extends StatefulWidget {
  final VideoItem video;
  final bool isActive;

  const VideoPlayerCard({
    super.key,
    required this.video,
    required this.isActive,
  });

  @override
  State<VideoPlayerCard> createState() => _VideoPlayerCardState();
}

class _VideoPlayerCardState extends State<VideoPlayerCard>
    with TickerProviderStateMixin {
  VideoPlayerController? _controller;
  bool _controllerReady = false;
  bool _firstFrameRendered = false;
  bool _isLiked = false;
  bool _showPaywall = false;
  bool _paywallDismissed = false;
  bool _isScrubbing = false;
  Timer? _paywallTimer;
  final List<_HeartEntry> _hearts = [];
  int _heartIdCounter = 0;

  late AnimationController _pauseIconController;
  late Animation<double> _pauseIconOpacity;
  late AnimationController _fadeInController;

  @override
  void initState() {
    super.initState();
    _pauseIconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pauseIconOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pauseIconController, curve: Curves.easeOut),
    );
    _fadeInController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    if (widget.isActive) {
      _initializeVideo();
    }
  }

  @override
  void didUpdateWidget(VideoPlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _initializeVideo();
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller?.pause();
      _paywallTimer?.cancel();
    }
  }

  Future<void> _initializeVideo() async {
    _controller?.dispose();
    _firstFrameRendered = false;
    _fadeInController.value = 0.0;

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video.url),
    );
    _controller = controller;

    try {
      await controller.initialize();
      controller.setLooping(true);
      // Start muted so autoplay works on web (Chrome blocks unmuted autoplay
      // before user interaction). Volume is restored on first user gesture.
      controller.setVolume(0.0);

      if (mounted && widget.isActive) {
        setState(() => _controllerReady = true);
        controller.play();
        _startPaywallMonitor();
        _waitForFirstFrame(controller);
      }
    } catch (e) {
      debugPrint('Video init error: $e');
    }
  }

  void _waitForFirstFrame(VideoPlayerController controller) {
    void listener() {
      if (!mounted || _firstFrameRendered) return;
      final value = controller.value;
      if (value.isInitialized && value.isPlaying) {
        _revealVideo(controller, listener);
      }
    }

    controller.addListener(listener);

    // Poll-based fallback for web where listener events can be unreliable
    _pollForPlayback(controller, listener, 0);
  }

  void _pollForPlayback(
      VideoPlayerController controller, void Function() listener, int attempt) {
    if (!mounted || _firstFrameRendered) return;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted || _firstFrameRendered) return;

      final value = controller.value;
      if (value.isInitialized && value.isPlaying) {
        _revealVideo(controller, listener);
        return;
      }

      // Retry up to 20 times (~6 seconds total), then give up only if initialized
      if (attempt < 20) {
        _pollForPlayback(controller, listener, attempt + 1);
      } else if (value.isInitialized) {
        _revealVideo(controller, listener);
      }
    });
  }

  void _revealVideo(VideoPlayerController controller, void Function() listener) {
    if (_firstFrameRendered) return;
    setState(() => _firstFrameRendered = true);
    _fadeInController.forward();
    controller.removeListener(listener);
  }

  void _startPaywallMonitor() {
    _paywallTimer?.cancel();
    if (_paywallDismissed) return;

    _paywallTimer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      final controller = _controller;
      if (controller == null || !controller.value.isInitialized) return;

      final position = controller.value.position;
      if (position.inSeconds >= 10 && !_showPaywall && !_paywallDismissed) {
        controller.pause();
        setState(() => _showPaywall = true);
        timer.cancel();
      }
    });
  }

  void _handleDoubleTap(TapDownDetails details) {
    _unmute();
    final position = details.localPosition;
    final id = _heartIdCounter++;

    setState(() {
      _isLiked = true;
      _hearts.add(_HeartEntry(id: id, position: position));
    });
  }

  void _removeHeart(int id) {
    setState(() {
      _hearts.removeWhere((h) => h.id == id);
    });
  }

  void _unmute() {
    final controller = _controller;
    if (controller != null && controller.value.volume == 0.0) {
      controller.setVolume(1.0);
      setState(() {});
    }
  }

  void _handleSingleTap() {
    _unmute();
    if (_showPaywall) return;
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      controller.pause();
      _pauseIconController.forward();
    } else {
      controller.play();
      _pauseIconController.reverse();
    }
    setState(() {});
  }

  void _onPaywallUnlock() {
    setState(() {
      _showPaywall = false;
      _paywallDismissed = true;
    });
    _controller?.play();
    _pauseIconController.reverse();
  }

  void _onPaywallDismiss() {
    setState(() {
      _showPaywall = false;
      _paywallDismissed = true;
    });
    _controller?.seekTo(Duration.zero);
    _controller?.play();
    _pauseIconController.reverse();
  }

  @override
  void dispose() {
    _paywallTimer?.cancel();
    _controller?.dispose();
    _pauseIconController.dispose();
    _fadeInController.dispose();
    super.dispose();
  }

  bool get _videoReady => _controllerReady && _controller != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video layer sits behind everything — always in tree once ready
          if (_videoReady) _buildVideoLayer(),

          // Shimmer on TOP — fades out once first frame is rendered
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _firstFrameRendered ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              child: const ShimmerLoading(),
            ),
          ),

          // Gradient overlays for readability
          if (_firstFrameRendered) ...[
            _buildTopGradient(),
            _buildBottomGradient(),
          ],

          // Tap gesture area
          if (_videoReady)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _handleSingleTap,
                onDoubleTapDown: _handleDoubleTap,
                onDoubleTap: () {},
              ),
            ),

          // Heart animations
          ..._hearts.map((heart) => HeartAnimationOverlay(
                key: ValueKey(heart.id),
                position: heart.position,
                onComplete: () => _removeHeart(heart.id),
              )),

          // Pause icon
          if (_videoReady)
            Center(
              child: AnimatedBuilder(
                animation: _pauseIconOpacity,
                builder: (context, child) {
                  if (_pauseIconOpacity.value == 0) {
                    return const SizedBox.shrink();
                  }
                  return Opacity(
                    opacity: _pauseIconOpacity.value,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.4),
                      ),
                      child: const Icon(
                        Icons.pause_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  );
                },
              ),
            ),

          // Bottom UI overlay (info + actions)
          if (_firstFrameRendered && !_showPaywall)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VideoOverlayUI(
                    video: widget.video,
                    isLiked: _isLiked,
                    onLikeTap: () => setState(() => _isLiked = !_isLiked),
                  ),
                  if (_controller != null)
                    VideoProgressBar(
                      controller: _controller!,
                      isScrubbing: _isScrubbing,
                      onScrubbingChanged: (v) =>
                          setState(() => _isScrubbing = v),
                      onSeek: (duration) {
                        _controller!.seekTo(duration);
                        _controller!.play();
                        _pauseIconController.reverse();
                        setState(() {});
                      },
                    ),
                ],
              ),
            ),

          // Muted indicator — tap anywhere to unmute
          if (_firstFrameRendered &&
              _controller != null &&
              _controller!.value.volume == 0.0)
            Positioned(
              top: MediaQuery.of(context).padding.top + 48,
              right: 16,
              child: GestureDetector(
                onTap: _unmute,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.volume_off_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),

          // Paywall overlay
          if (_showPaywall)
            PaywallOverlay(
              episodeTitle: widget.video.title,
              onUnlock: _onPaywallUnlock,
              onDismiss: _onPaywallDismiss,
            ),
        ],
      ),
    );
  }

  Widget _buildVideoLayer() {
    final controller = _controller!;
    final size = controller.value.size;

    // On web, size can be (0, 0) — fall back to filling the space directly
    if (size.width > 0 && size.height > 0) {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: VideoPlayer(controller),
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: VideoPlayer(controller),
    );
  }

  Widget _buildTopGradient() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 120,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.6),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomGradient() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 250,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withValues(alpha: 0.8),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _HeartEntry {
  final int id;
  final Offset position;
  const _HeartEntry({required this.id, required this.position});
}
