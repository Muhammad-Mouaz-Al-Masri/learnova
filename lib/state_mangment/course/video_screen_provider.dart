import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:dio/dio.dart';
import 'package:learnova/Models/courses/note_model.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/features/HomePage/courses/note_repo.dart';
import 'package:learnova/features/HomePage/courses/progress_repo.dart';
import 'package:learnova/widgets/loading_widget.dart'; // ✅ استيراد withMinimumLoading

class VideoScreenProvider extends ChangeNotifier {
  final String playbackUrl;
  final String lessonTitle;
  final int lessonId;
  String? localPath;
  final int currentUserId;

  BetterPlayerController? _playerController;
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedTabIndex = 1;
  bool _subtitlesEnabled = true;
  String _chapterTitle = '';
  Timer? _progressTimer;
  final ProgressRepo _progressRepo = ProgressRepo();
  bool _completionSent = false;

  List<NoteModel> _notes = [];
  bool _isLoadingNotes = false;
  String? _notesError;

  List<NoteModel> _privateNotes = [];
  bool _isLoadingPrivateNotes = false;
  String? _privateNotesError;

  bool _isSubmittingNote = false;

  double _playbackSpeed = 1.0;
  double get playbackSpeed => _playbackSpeed;
  final List<double> availableSpeeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

  BetterPlayerController? get playerController => _playerController;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedTabIndex => _selectedTabIndex;
  bool get subtitlesEnabled => _subtitlesEnabled;
  String get chapterTitle => _chapterTitle;
  List<NoteModel> get notes => _notes;
  bool get isLoadingNotes => _isLoadingNotes;
  String? get notesError => _notesError;
  List<NoteModel> get privateNotes => _privateNotes;
  bool get isLoadingPrivateNotes => _isLoadingPrivateNotes;
  String? get privateNotesError => _privateNotesError;
  bool get isSubmittingNote => _isSubmittingNote;

  VideoScreenProvider({
    required this.playbackUrl,
    required this.lessonTitle,
    required this.lessonId,
    this.localPath,
    required this.currentUserId,
  }) {
    _chapterTitle = 'Chapter 4: The Adaptive Brain';
    debugPrint('🔍 VideoScreenProvider created');
    debugPrint('📝 Lesson ID: $lessonId');
    debugPrint('📂 Local path: $localPath');
    _initPlayer();
    fetchNotes();
    fetchPrivateNotes();
  }

  bool isNoteOwner(NoteModel note) {
    return note.studentId == currentUserId;
  }

  void seekToTimestamp(int seconds) async {
    try {
      if (_playerController != null) {
        await _playerController!.seekTo(Duration(seconds: seconds));
        debugPrint('⏩ Seeking to: $seconds seconds');
      }
    } catch (e) {
      debugPrint('❌ Error seeking: $e');
    }
  }

  Future<void> setPlaybackSpeed(double speed) async {
    _playbackSpeed = speed;
    notifyListeners();
    try {
      if (_playerController?.videoPlayerController != null) {
        await _playerController!.videoPlayerController!.setSpeed(speed);
        debugPrint('⏩ Speed set to: ${speed}x');
      }
    } catch (e) {
      debugPrint('❌ Failed to set speed: $e');
    }
  }

  void setLocalPath(String? path) {
    if (localPath == path) return;
    localPath = path;
    _reinitializePlayer();
  }

  // ✅ إضافة withMinimumLoading لتهيئة المشغل
  Future<void> _initPlayer() async {
    _isLoading = true;
    _errorMessage = null;
    _completionSent = false;
    await PrefHelper.saveLastVideo1('video_$lessonId');
    await PrefHelper.saveLastVideo2('video_$lessonId');
    debugPrint('🟣 تم حفظ آخر فيديو: video_$lessonId');

    notifyListeners();

    try {
      // تغليف عملية التهيئة بـ withMinimumLoading لضمان ظهور التحميل لثانيتين
      await withMinimumLoading(() async {
        if (localPath != null && localPath!.isNotEmpty) {
          final file = File(localPath!);
          if (!file.existsSync()) {
            debugPrint('❌ File does not exist: $localPath');
            _errorMessage = 'Downloaded file not found.';
            return;
          }

          debugPrint('✅ Playing LOCAL file: $localPath');
          debugPrint('📝 Lesson ID for local playback: $lessonId');

          final dataSource = BetterPlayerDataSource(
            BetterPlayerDataSourceType.file,
            localPath!,
          );

          _playerController = BetterPlayerController(
            BetterPlayerConfiguration(
              autoPlay: false,
              looping: false,
              aspectRatio: 16 / 9,
              fit: BoxFit.contain,
              controlsConfiguration: BetterPlayerControlsConfiguration(
                playIcon: Icons.play_arrow_rounded,
                pauseIcon: Icons.pause_rounded,
                showControls: true,
                enableAudioTracks: false,
                enableSubtitles: false,
                enablePlayPause: true,
                enableProgressBar: true,
                enableSkips: false,
                enableFullscreen: true,
                enableQualities: true,
                enablePlaybackSpeed: true,
              ),
              errorBuilder: _buildErrorWidget,
            ),
          );

          await _playerController!.setupDataSource(dataSource);

          _playerController!.videoPlayerController?.addListener(
            _checkVideoCompletion,
          );

          debugPrint('🔄 Starting progress timer for LOCAL file...');
          _startProgressTimer();
          return;
        }

        // تشغيل من الشبكة
        final token = await PrefHelper.getToken();
        final Map<String, String> headers = {};
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }

        debugPrint('🌐 Playing NETWORK video for lesson: $lessonId');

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
            autoPlay: false,
            looping: false,
            aspectRatio: 16 / 9,

            fit: BoxFit.contain,
            controlsConfiguration: BetterPlayerControlsConfiguration(
              playIcon: Icons.play_arrow_rounded,
              pauseIcon: Icons.pause_rounded,
              showControls: true,
              enableAudioTracks: false,
              enableSubtitles: false,
              enablePlayPause: true,
              enableProgressBar: true,
              enableSkips: false,
              enableFullscreen: true,
              enableQualities: true,
              enablePlaybackSpeed: true,
            ),
            errorBuilder: _buildErrorWidget,
          ),
        );

        await _playerController!.setupDataSource(dataSource);

        _playerController!.videoPlayerController?.addListener(
          _checkVideoCompletion,
        );

        await _loadSavedProgress();
        debugPrint('🔄 Starting progress timer for NETWORK...');
        _startProgressTimer();
      }());

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ اكتشاف نهاية الفيديو
  void _checkVideoCompletion() {
    if (_completionSent) return;

    final videoPlayer = _playerController?.videoPlayerController;
    if (videoPlayer == null) return;

    final position = videoPlayer.value.position;
    final duration = videoPlayer.value.duration;

    if (duration!.inSeconds > 0 &&
        position.inSeconds >= duration.inSeconds - 1) {
      _completionSent = true;
      debugPrint('🎉 Video completed! Lesson $lessonId');
      debugPrint(
        '   Duration: ${duration.inSeconds}s, Position: ${position.inSeconds}s',
      );
      _sendProgress(isFinished: true);
    }
  }

  Future<void> _reinitializePlayer() async {
    _playerController?.dispose();
    _playerController = null;
    _progressTimer?.cancel();
    _completionSent = false;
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
    debugPrint('✅ Progress timer started - will send every 10 seconds');
    _progressTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _sendProgress();
    });
  }

  void _sendProgress({bool isFinished = false}) async {
    if (_playerController == null) return;

    if (_completionSent && !isFinished) return;

    final position = _playerController!.videoPlayerController?.value.position;
    if (position == null) return;

    debugPrint('========================================');
    debugPrint('📤 Sending progress...');
    debugPrint('📝 Lesson ID: $lessonId');
    debugPrint('⏱️ Watched seconds: ${position.inSeconds}');
    debugPrint('✅ Is finished: $isFinished');
    debugPrint('========================================');

    try {
      await _progressRepo.updateProgress(
        lessonId,
        position.inSeconds,
        isFinished: isFinished,
      );
      debugPrint('✅ Progress sent successfully');
    } catch (e) {
      debugPrint('❌ Progress update failed: $e');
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
    _completionSent = false;
    await _initPlayer();
  }

  void toggleSubtitles(bool value) {
    _subtitlesEnabled = value;
    notifyListeners();
  }

  void changeTab(int index) {
    _selectedTabIndex = index;
    if (index == 0 && _privateNotes.isEmpty && !_isLoadingPrivateNotes) {
      fetchPrivateNotes();
    }
    notifyListeners();
  }

  String formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> fetchNotes() async {
    _isLoadingNotes = true;
    _notesError = null;
    notifyListeners();
    try {
      final repo = NoteRepo();
      _notes = await repo.getPublicNotes(lessonId);
      _isLoadingNotes = false;
      notifyListeners();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        _notes = [];
        _notesError = 'No public notes yet';
      } else {
        _notesError = 'No public notes yet';
      }
      _isLoadingNotes = false;
      notifyListeners();
    } catch (e) {
      _notesError = 'No public notes yet';
      _isLoadingNotes = false;
      notifyListeners();
    }
  }

  Future<void> fetchPrivateNotes() async {
    _isLoadingPrivateNotes = true;
    _privateNotesError = null;
    notifyListeners();
    try {
      final repo = NoteRepo();
      final allPrivate = await repo.getPrivateNotes();
      _privateNotes = allPrivate.where((n) => n.lessonId == lessonId).toList();
      _isLoadingPrivateNotes = false;
      notifyListeners();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        _privateNotes = [];
        _privateNotesError = 'No private Notes yet';
      } else {
        _privateNotesError = 'No private Notes yet';
      }
      _isLoadingPrivateNotes = false;
      notifyListeners();
    } catch (e) {
      _privateNotesError = 'No private Notes yet';
      _isLoadingPrivateNotes = false;
      notifyListeners();
    }
  }

  Future<bool> addPublicNote(String noteText, int timestampSeconds) async {
    _isSubmittingNote = true;
    notifyListeners();

    try {
      final repo = NoteRepo();

      // 1. إضافة الملاحظة
      await repo.addNote(
        lessonId: lessonId,
        noteText: noteText,
        videoTimestampSeconds: timestampSeconds,
        isPrivate: false,
      );

      // 2. إعادة جلب الملاحظات بعد نجاح الإضافة
      try {
        await fetchNotes();
      } catch (e) {
        debugPrint('⚠️ Note added, but failed to refresh public notes: $e');
      }

      _isSubmittingNote = false;
      notifyListeners();

      // الإضافة نجحت
      return true;
    } catch (e) {
      debugPrint('❌ Failed to add public note: $e');

      _isSubmittingNote = false;
      notifyListeners();

      return false;
    }
  }

  Future<bool> addPrivateNote(String noteText, int timestampSeconds) async {
    _isSubmittingNote = true;
    notifyListeners();

    try {
      final repo = NoteRepo();

      // 1. إضافة الملاحظة
      await repo.addNote(
        lessonId: lessonId,
        noteText: noteText,
        videoTimestampSeconds: timestampSeconds,
        isPrivate: true,
      );

      // 2. إعادة جلب الملاحظات الخاصة بعد نجاح الإضافة
      try {
        await fetchPrivateNotes();
      } catch (e) {
        debugPrint('⚠️ Note added, but failed to refresh private notes: $e');
      }

      _isSubmittingNote = false;
      notifyListeners();

      // الإضافة نجحت
      return true;
    } catch (e) {
      debugPrint('❌ Failed to add private note: $e');

      _isSubmittingNote = false;
      notifyListeners();

      return false;
    }
  }

  Future<bool> updatePublicNote(NoteModel note, String newText) async {
    try {
      final repo = NoteRepo();
      final noteId = note.noteId ?? note.studentId;
      final success = await repo.updateNote(noteId: noteId, noteText: newText);
      if (success) {
        await fetchNotes();
      }
      return success;
    } catch (e) {
      debugPrint('Failed to update note: $e');
      return false;
    }
  }

  Future<bool> updatePrivateNote(NoteModel note, String newText) async {
    try {
      final repo = NoteRepo();
      final noteId = note.noteId ?? note.studentId;
      final success = await repo.updateNote(noteId: noteId, noteText: newText);
      if (success) {
        await fetchPrivateNotes();
      }
      return success;
    } catch (e) {
      debugPrint('Failed to update private note: $e');
      return false;
    }
  }

  Future<bool> deletePublicNote(NoteModel note) async {
    try {
      final repo = NoteRepo();
      final noteId = note.noteId ?? note.studentId;
      final success = await repo.deleteNote(noteId: noteId);
      if (success) {
        await fetchNotes();
      }
      return success;
    } catch (e) {
      debugPrint('Failed to delete note: $e');
      return false;
    }
  }

  Future<bool> deletePrivateNote(NoteModel note) async {
    try {
      final repo = NoteRepo();
      final noteId = note.noteId ?? note.studentId;
      final success = await repo.deleteNote(noteId: noteId);
      if (success) {
        await fetchPrivateNotes();
      }
      return success;
    } catch (e) {
      debugPrint('Failed to delete private note: $e');
      return false;
    }
  }

  Future<bool> copyNoteToPrivate(NoteModel note) async {
    _isSubmittingNote = true;
    notifyListeners();

    try {
      final repo = NoteRepo();
      await repo.copyToPrivateNotes(
        lessonId: note.lessonId,
        noteText: note.noteText,
        videoTimestampSeconds: note.videoTimestampSeconds,
      );
      await fetchPrivateNotes();
      _isSubmittingNote = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Failed to copy note to private: $e');
      _isSubmittingNote = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _sendProgress();
    _playerController?.videoPlayerController?.removeListener(
      _checkVideoCompletion,
    );
    _playerController?.dispose();
    super.dispose();
  }
}
