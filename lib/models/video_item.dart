class VideoItem {
  final String id;
  final String title;
  final String url;
  final String episodeLabel;
  final Duration duration;

  const VideoItem({
    required this.id,
    required this.title,
    required this.url,
    required this.episodeLabel,
    required this.duration,
  });

  static List<VideoItem> sampleVideos = const [
    VideoItem(
      id: '1',
      title: 'The Secret Garden',
      url:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      episodeLabel: 'Episode 1',
      duration: Duration(seconds: 15),
    ),
    VideoItem(
      id: '2',
      title: 'Lost in Time',
      url:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      episodeLabel: 'Episode 2',
      duration: Duration(seconds: 15),
    ),
    VideoItem(
      id: '3',
      title: 'Midnight Whispers',
      url:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      episodeLabel: 'Episode 3',
      duration: Duration(seconds: 60),
    ),
    VideoItem(
      id: '4',
      title: 'Echoes of Tomorrow',
      url:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      episodeLabel: 'Episode 4',
      duration: Duration(seconds: 15),
    ),
  ];
}
