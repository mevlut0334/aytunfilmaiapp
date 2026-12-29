import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/config.dart';
import 'series_api.dart';

/// Videoyu yatay ve tam ekran oynatır.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.videos});

  /// Bölümün bütün dillerdeki videoları; ilki ilk oynatılandır.
  final List<Video> videos;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late Video _selected = widget.videos.first;
  late VideoPlayerController _video = _controller(_selected);
  bool _controls = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _start(Duration.zero);
  }

  VideoPlayerController _controller(Video video) {
    return VideoPlayerController.networkUrl(Uri.parse(video.url));
  }

  /// Videoyu hazırlar ve verilen yerden başlatır.
  Future<void> _start(Duration position) async {
    final video = _video;

    try {
      await video.initialize();

      // Beklerken ekran kapanmış ya da dil yeniden değişmiş olabilir.
      if (!mounted || video != _video) {
        return;
      }

      await video.seekTo(position);
      await video.play();
    } catch (e) {
      if (video == _video) {
        _error = '$e';
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  /// Dili değiştirir; video kaldığı yerden devam eder.
  void _changeLanguage(Video video) {
    if (video == _selected) {
      return;
    }

    final old = _video;

    // Önceki dil henüz yüklenmediyse konumu sıfırdır.
    if (!old.value.isInitialized && _error == null) {
      return;
    }

    final position = old.value.position;

    setState(() {
      _selected = video;
      _video = _controller(video);
      _error = null;
    });

    old.dispose();
    _start(position);
  }

  @override
  void dispose() {
    _video.dispose();

    // Diğer ekranlar yeniden dikey olur.
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }

  void _seek(int seconds) {
    _video.seekTo(_video.value.position + Duration(seconds: seconds));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _controls = !_controls),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(child: _picture()),
            if (_controls) _controlLayer(),
          ],
        ),
      ),
    );
  }

  Widget _picture() {
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(_error!, style: const TextStyle(color: Colors.white)),
      );
    }

    if (!_video.value.isInitialized) {
      return CircularProgressIndicator(color: AppConfig.accentColor);
    }

    return AspectRatio(
      aspectRatio: _video.value.aspectRatio,
      child: VideoPlayer(_video),
    );
  }

  /// Ekrana dokununca görünen düğmeler.
  Widget _controlLayer() {
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            left: 8,
            top: 8,
            child: BackButton(
              color: Colors.white,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          if (widget.videos.length > 1)
            Positioned(right: 8, top: 8, child: _languageButton()),
          if (_video.value.isInitialized) ...[
            Center(
              child: ValueListenableBuilder(
                valueListenable: _video,
                builder: (_, value, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 32,
                  children: [
                    _button(Icons.replay_10, () => _seek(-10)),
                    _button(
                      value.isPlaying ? Icons.pause : Icons.play_arrow,
                      () => value.isPlaying ? _video.pause() : _video.play(),
                    ),
                    _button(Icons.forward_10, () => _seek(10)),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 16,
              child: VideoProgressIndicator(
                _video,
                // Dil değişince çubuk yeni videoya bağlansın.
                key: ValueKey(_video),
                allowScrubbing: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                colors: VideoProgressColors(
                  playedColor: AppConfig.accentColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _languageButton() {
    return PopupMenuButton<Video>(
      icon: const Icon(Icons.language, color: Colors.white),
      initialValue: _selected,
      onSelected: _changeLanguage,
      itemBuilder: (_) => [
        for (final video in widget.videos)
          PopupMenuItem(
            value: video,
            child: Text(video.language.toUpperCase()),
          ),
      ],
    );
  }

  Widget _button(IconData icon, VoidCallback onPressed) {
    return IconButton(
      iconSize: 48,
      color: Colors.white,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}