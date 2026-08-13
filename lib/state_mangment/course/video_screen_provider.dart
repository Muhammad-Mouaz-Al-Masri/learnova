import 'dart:async';
import 'package:flutter/material.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:dio/dio.dart';
import 'package:learnova/Models/courses/note_model.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/features/HomePage/courses/note_repo.dart';
import 'package:learnova/features/HomePage/courses/progress_repo.dart';

class VideoScreenProvider extends ChangeNotifier {
  final String playbackUrl;
  final String lessonTitle;
  final int lessonId;
  String? localPath;

  // ✅ معرف المستخدم الحالي
  late int currentUserId;

  BetterPlayerController? _playerController;
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedTabIndex = 1;
  bool _subtitlesEnabled = true;
  String _chapterTitle = '';
  Timer? _progressTimer;
  final ProgressRepo _progressRepo = ProgressRepo();

  // ملاحظات عامة
  List<NoteModel> _notes = [];
  bool _isLoadingNotes = false;
  String? _notesError;

  // ملاحظات خاصة
  List<NoteModel> _privateNotes = [];
  bool _isLoadingPrivateNotes = false;
  String? _privateNotesError;

  // حالة إرسال ملاحظة
  bool _isSubmittingNote = false;

  // Getters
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
  }) {
    _chapterTitle = 'Chapter 4: The Adaptive Brain';
    _initPlayer();
    fetchNotes();
    fetchPrivateNotes();
  }

  // ✅ تعيين معرف المستخدم الحالي
  void setCurrentUserId(int userId) {
    currentUserId = userId;
  }

  // ✅ التحقق مما إذا كان المستخدم هو مالك الملاحظة
  // ✅ التحقق مما إذا كان المستخدم هو مالك الملاحظة
  bool isNoteOwner(NoteModel note) {
    return note.studentId == currentUserId;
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
        // تشغيل من ملف محلي
        final dataSource = BetterPlayerDataSource(
          BetterPlayerDataSourceType.file,
          localPath!,
        );

        _playerController = BetterPlayerController(
          BetterPlayerConfiguration(
            autoPlay: true,
            looping: false,
            aspectRatio: 16 / 9,
            fit: BoxFit.contain,
            controlsConfiguration: BetterPlayerControlsConfiguration(
              showControls: true,
              enableAudioTracks: false,
              enableSubtitles: false,
              enablePlayPause: true,
              enableProgressBar: true,
              enableSkips: false,
              enableFullscreen: true,
              enableQualities: true,
              enablePlaybackSpeed: false,
            ),
            errorBuilder: _buildErrorWidget,
          ),
        );

        await _playerController!.setupDataSource(dataSource);
        _isLoading = false;
        notifyListeners();
        return;
      }

      // تشغيل من الشبكة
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
          controlsConfiguration: BetterPlayerControlsConfiguration(
            showControls: true,
            enableAudioTracks: false,
            enableSubtitles: false,
            enablePlayPause: true,
            enableProgressBar: true,
            enableSkips: false,
            enableFullscreen: true,
            enableQualities: true,
            enablePlaybackSpeed: false,
          ),
          errorBuilder: _buildErrorWidget,
        ),
      );

      await _playerController!.setupDataSource(dataSource);

      await _loadSavedProgress();
      _isLoading = false;
      notifyListeners();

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
        _notesError = null;
      } else {
        _notesError = e.toString();
      }
      _isLoadingNotes = false;
      notifyListeners();
    } catch (e) {
      _notesError = e.toString();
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
        _privateNotesError = null;
      } else {
        _privateNotesError = e.toString();
      }
      _isLoadingPrivateNotes = false;
      notifyListeners();
    } catch (e) {
      _privateNotesError = e.toString();
      _isLoadingPrivateNotes = false;
      notifyListeners();
    }
  }

  // ✅ إضافة ملاحظة عامة
  Future<bool> addPublicNote(String noteText, int timestampSeconds) async {
    _isSubmittingNote = true;
    notifyListeners();

    try {
      final repo = NoteRepo();
      final note = await repo.addNote(
        lessonId: lessonId,
        noteText: noteText,
        videoTimestampSeconds: timestampSeconds,
        isPrivate: false,
      );
      _notes.insert(0, note);
      _isSubmittingNote = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Failed to add note: $e');
      _isSubmittingNote = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ إضافة ملاحظة خاصة
  Future<bool> addPrivateNote(String noteText, int timestampSeconds) async {
    _isSubmittingNote = true;
    notifyListeners();

    try {
      final repo = NoteRepo();
      final note = await repo.addNote(
        lessonId: lessonId,
        noteText: noteText,
        videoTimestampSeconds: timestampSeconds,
        isPrivate: true,
      );
      _privateNotes.insert(0, note);
      _isSubmittingNote = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Failed to add private note: $e');
      _isSubmittingNote = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ تعديل ملاحظة عامة
  Future<bool> updatePublicNote(NoteModel note, String newText) async {
    try {
      final repo = NoteRepo();
      final noteId = note.id ?? note.studentId;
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

  // ✅ حذف ملاحظة عامة
  Future<bool> deletePublicNote(NoteModel note) async {
    try {
      final repo = NoteRepo();
      final noteId = note.id ?? note.studentId;
      final success = await repo.deleteNote(noteId: noteId);
      if (success) {
        _notes.removeWhere((n) => (n.id ?? n.studentId) == noteId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint('Failed to delete note: $e');
      return false;
    }
  }

  /*// ✅ تحويل ملاحظة عامة إلى خاصة
  Future<bool> makeNotePrivate(NoteModel note) async {
    try {
      final repo = NoteRepo();
      final noteId = note.id ?? note.studentId;
      final success = await repo.makeNotePrivate(noteId: noteId);
      if (success) {
        _notes.removeWhere((n) => (n.id ?? n.studentId) == noteId);
        notifyListeners();
        await fetchPrivateNotes();
      }
      return success;
    } catch (e) {
      debugPrint('Failed to make note private: $e');
      return false;
    }
  }*/

  // ✅ نسخ ملاحظة إلى الملاحظات الخاصة
  Future<bool> copyNoteToPrivate(NoteModel note) async {
    _isSubmittingNote = true;
    notifyListeners();

    try {
      final repo = NoteRepo();
      final privateNote = await repo.copyToPrivateNotes(
        lessonId: note.lessonId,
        noteText: note.noteText,
        videoTimestampSeconds: note.videoTimestampSeconds,
      );
      _privateNotes.insert(0, privateNote);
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
    _playerController?.dispose();
    super.dispose();
  }
}
