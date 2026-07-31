import 'dart:async';
import 'package:flutter/material.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/features/HomePage/courses/progress_repo.dart';

class VideoScreenProvider extends ChangeNotifier {
  final String playbackUrl;
  final String lessonTitle;
  final int lessonId;
  String? localPath;

  BetterPlayerController? _playerController;
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedTabIndex = 1;
  bool _subtitlesEnabled = true;
  String _chapterTitle = '';
  Timer? _progressTimer;
  final ProgressRepo _progressRepo = ProgressRepo();

  BetterPlayerController? get playerController => _playerController;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedTabIndex => _selectedTabIndex;
  bool get subtitlesEnabled => _subtitlesEnabled;
  String get chapterTitle => _chapterTitle;

  VideoScreenProvider({
    required this.playbackUrl,
    required this.lessonTitle,
    required this.lessonId,
    this.localPath,
  }) {
    _chapterTitle = 'Chapter 4: The Adaptive Brain';
    _initPlayer();
  }

  void setLocalPath(String? path) {
    if (localPath == path) return;
    localPath = path;
    _reinitializePlayer();
  }

  Future<void> _initPlayer() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (localPath != null && localPath!.isNotEmpty) {
        // ---------- تشغيل من ملف محلي ----------
        final dataSource = BetterPlayerDataSource(
          BetterPlayerDataSourceType.file,
          localPath!, // المسار الخام مباشرة، بدون file://
        );

        _playerController = BetterPlayerController(
          BetterPlayerConfiguration(
            autoPlay: true,
            looping: false,
            aspectRatio: 16 / 9,
            fit: BoxFit.contain,
            controlsConfiguration: const BetterPlayerControlsConfiguration(
              showControls: true,
              enableAudioTracks: false,
              enableSubtitles: false,
              enablePlayPause: true,
              enableProgressBar: true,
              enableSkips: false,
              enableFullscreen: true,
              enableQualities: true,
              enablePlaybackSpeed: false,
              overflowMenuIcon: Icons.high_quality,
            ),
            errorBuilder: _buildErrorWidget,
          ),
        );

        await _playerController!.setupDataSource(dataSource);
        _isLoading = false;
        notifyListeners();
        return;
      }

      // ---------- تشغيل من الشبكة ----------
      final token = await PrefHelper.getToken();
      final Map<String, String> headers = {};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final dataSource = BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        playbackUrl,
        cacheConfiguration: BetterPlayerCacheConfiguration(
          useCache: true,
          maxCacheSize: 200 * 1024 * 1024,
          maxCacheFileSize: 100 * 1024 * 1024,
        ),
        headers: headers,
      );

      _playerController = BetterPlayerController(
        BetterPlayerConfiguration(
          autoPlay: true,
          looping: false,
          aspectRatio: 16 / 9,
          fit: BoxFit.contain,
          controlsConfiguration: const BetterPlayerControlsConfiguration(
            showControls: true,
            enableAudioTracks: false,
            enableSubtitles: false,
            enablePlayPause: true,
            enableProgressBar: true,
            enableSkips: false,
            enableFullscreen: true,
            enableQualities: true,
            enablePlaybackSpeed: false,
            overflowMenuIcon: Icons.high_quality,
          ),
          errorBuilder: _buildErrorWidget,
        ),
      );

      await _playerController!.setupDataSource(dataSource);

      // تحميل التقدم السابق والانتقال إليه
      await _loadSavedProgress();
      _isLoading = false;
      notifyListeners();

      // بدء إرسال التقدم كل 10 ثوانٍ
      _startProgressTimer();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reinitializePlayer() async {
    _playerController?.dispose();
    _playerController = null;
    _progressTimer?.cancel();
    await _initPlayer();
  }

  Future<void> _loadSavedProgress() async {
    try {
      final progress = await _progressRepo.getProgress(lessonId);
      if (progress != null) {
        final seconds =
            int.tryParse(progress['watched_seconds'].toString()) ?? 0;
        if (seconds > 0 && _playerController != null) {
          _playerController!.seekTo(Duration(seconds: seconds));
        }
      }
    } catch (_) {}
  }

  void _startProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _sendProgress();
    });
  }

  void _sendProgress({bool isFinished = false}) async {
    if (_playerController == null) return;
    final position = _playerController!.videoPlayerController?.value.position;
    if (position == null) return;
    try {
      await _progressRepo.updateProgress(
        lessonId,
        position.inSeconds,
        isFinished: isFinished,
      );
    } catch (e) {
      debugPrint("Progress update failed: $e");
    }
  }

  Future<void> markAsCompleted() async {
    if (_playerController != null) {
      final position = _playerController!.videoPlayerController?.value.position;
      if (position != null) {
        await _progressRepo.updateProgress(
          lessonId,
          position.inSeconds,
          isFinished: true,
        );
      }
      await _progressRepo.markCompleted(lessonId);
    }
  }

  Widget _buildErrorWidget(BuildContext context, String? errorMessage) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 8),
          Text(
            errorMessage ?? 'حدث خطأ غير معروف',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => retry(),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  void retry() {
    _retryPlayback();
  }

  Future<void> _retryPlayback() async {
    _playerController?.dispose();
    _playerController = null;
    _progressTimer?.cancel();
    await _initPlayer();
  }

  void toggleSubtitles(bool value) {
    _subtitlesEnabled = value;
    notifyListeners();
  }

  void changeTab(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  String formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _sendProgress();
    _playerController?.dispose();
    super.dispose();
  }
}
