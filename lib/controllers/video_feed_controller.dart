import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/video_item.dart';

class VideoFeedController extends ChangeNotifier {
  final List<VideoItem> videos;
  final Map<int, VideoPlayerController> _controllers = {};
  final Map<int, bool> _initializedFlags = {};
  int _currentIndex = 0;

  VideoFeedController({required this.videos});

  int get currentIndex => _currentIndex;

  VideoPlayerController? getController(int index) => _controllers[index];

  bool isInitialized(int index) => _initializedFlags[index] ?? false;

  Future<void> initializeAtIndex(int index) async {
    if (_controllers.containsKey(index)) return;

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(videos[index].url),
    );
    _controllers[index] = controller;

    await controller.initialize();
    controller.setLooping(true);
    controller.setVolume(1.0);
    _initializedFlags[index] = true;
    notifyListeners();
  }

  Future<void> preloadAdjacent(int index) async {
    if (index + 1 < videos.length) {
      initializeAtIndex(index + 1);
    }
    if (index - 1 >= 0) {
      initializeAtIndex(index - 1);
    }
  }

  void onPageChanged(int index) {
    final previousController = _controllers[_currentIndex];
    previousController?.pause();
    previousController?.seekTo(Duration.zero);

    _currentIndex = index;

    final currentController = _controllers[index];
    if (currentController != null && currentController.value.isInitialized) {
      currentController.play();
    }

    preloadAdjacent(index);
    notifyListeners();
  }

  void playCurrentVideo() {
    final controller = _controllers[_currentIndex];
    if (controller != null && controller.value.isInitialized) {
      controller.play();
    }
  }

  void pauseCurrentVideo() {
    _controllers[_currentIndex]?.pause();
  }

  void disposeController(int index) {
    _controllers[index]?.dispose();
    _controllers.remove(index);
    _initializedFlags.remove(index);
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    _initializedFlags.clear();
    super.dispose();
  }
}
