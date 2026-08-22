import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/core/utils/video_download_service.dart';
import 'package:learnova/features/HomePage/courses/download_repo.dart'
    hide VideoDownloadService;
import 'package:learnova/features/HomePage/courses/progress_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DownloadItem {
  final int contentId;
  final int courseId;

  final String title;
  final String courseTitle;
  final String thumbnailUrl;

  final int durationSeconds;

  String downloadUrl;

  /// الجودة التي تم تحميلها
  String quality;

  double progress;

  bool isCompleted;
  bool isDownloading;

  String? localPath;

  int? totalBytes;
  int? downloadedBytes;

  String? progressMessage;

  DownloadItem({
    required this.contentId,
    required this.title,
    required this.thumbnailUrl,
    required this.durationSeconds,
    required this.downloadUrl,

    this.courseId = 0,
    this.courseTitle = '',

    this.quality = 'Auto',

    this.progress = 0.0,

    this.isCompleted = false,
    this.isDownloading = false,

    this.localPath,

    this.totalBytes,
    this.downloadedBytes,

    this.progressMessage,
  });

  Map<String, dynamic> toJson() {
    return {
      'contentId': contentId,
      'courseId': courseId,

      'title': title,
      'courseTitle': courseTitle,

      'thumbnailUrl': thumbnailUrl,

      'durationSeconds': durationSeconds,

      'downloadUrl': downloadUrl,

      'quality': quality,

      'isCompleted': isCompleted,

      'localPath': localPath,
    };
  }

  factory DownloadItem.fromJson(Map<String, dynamic> json) {
    return DownloadItem(
      contentId: json['contentId'],

      courseId: json['courseId'] ?? 0,

      title: json['title'] ?? '',

      courseTitle: json['courseTitle'] ?? '',

      thumbnailUrl: json['thumbnailUrl'] ?? '',

      durationSeconds: json['durationSeconds'] ?? 0,

      downloadUrl: json['downloadUrl'] ?? '',

      quality: json['quality'] ?? 'Auto',

      isCompleted: json['isCompleted'] ?? false,

      localPath: json['localPath'],
    );
  }
}

class DownloadManagerProvider extends ChangeNotifier {
  final DownloadRepo _downloadRepo = DownloadRepo();

  final VideoDownloadService _videoService = VideoDownloadService();

  final ProgressRepo _progressRepo = ProgressRepo();

  final List<DownloadItem> _downloads = [];

  bool _offlineMode = false;

  bool _isOnline = true;

  bool _serverReachable = true;

  Timer? _serverCheckTimer;

  bool _isSyncingProgress = false;

  bool get isSyncingProgress => _isSyncingProgress;

  List<DownloadItem> get downloads => _downloads;

  bool get offlineMode => _offlineMode;

  bool get isOnline => _isOnline && _serverReachable;

  DownloadManagerProvider() {
    _loadSavedDownloads();

    _checkConnectivity();

    _listenToConnectivity();

    _startServerCheck();
  }

  // ============================================================
  // Connectivity
  // ============================================================

  Future<void> _checkConnectivity() async {
    try {
      final result = await Connectivity().checkConnectivity();

      _isOnline = result != ConnectivityResult.none;

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Connectivity error: $e');
    }
  }

  void _listenToConnectivity() {
    try {
      Connectivity().onConnectivityChanged.listen((result) async {
        _isOnline = result != ConnectivityResult.none;

        if (_isOnline) {
          await _checkServerReachable();

          if (_serverReachable) {
            await _syncProgress();
          }
        }

        notifyListeners();
      });
    } catch (e) {
      debugPrint('❌ Connectivity listener error: $e');
    }
  }

  // ============================================================
  // Server
  // ============================================================

  void _startServerCheck() {
    _serverCheckTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _checkServerReachable(),
    );

    _checkServerReachable();
  }

  Future<void> _checkServerReachable() async {
    final wasReachable = _serverReachable;

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 3),

          receiveTimeout: const Duration(seconds: 3),
        ),
      );

      final response = await dio.get('${ApiConfig.baseUrl}student/categories');

      _serverReachable = response.statusCode == 200;

      if (_serverReachable && !wasReachable) {
        await _syncProgress();
      }
    } catch (e) {
      _serverReachable = false;
    }

    notifyListeners();
  }

  // ============================================================
  // Progress Sync
  // ============================================================

  Future<void> _syncProgress() async {
    if (_isSyncingProgress) {
      return;
    }

    _isSyncingProgress = true;

    notifyListeners();

    try {
      await _progressRepo.syncPendingProgress();
    } catch (e) {
      debugPrint('❌ Progress sync failed: $e');
    } finally {
      _isSyncingProgress = false;

      notifyListeners();
    }
  }

  Future<void> syncProgressNow() async {
    if (_isSyncingProgress) {
      return;
    }

    await _syncProgress();
  }

  // ============================================================
  // Load Downloads
  // ============================================================

  Future<void> _loadSavedDownloads() async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = prefs.getString('downloaded_items');

    if (jsonString == null) {
      return;
    }

    try {
      final List<dynamic> list = json.decode(jsonString);

      _downloads.clear();

      for (final item in list) {
        final downloadItem = DownloadItem.fromJson(item);

        if (downloadItem.localPath != null &&
            downloadItem.localPath!.isNotEmpty) {
          final file = File(downloadItem.localPath!);

          if (!file.existsSync()) {
            continue;
          }
        }

        _downloads.add(downloadItem);
      }

      notifyListeners();

      await _saveDownloads();
    } catch (e) {
      debugPrint('❌ Failed loading downloads: $e');
    }
  }

  // ============================================================
  // Save Downloads
  // ============================================================

  Future<void> _saveDownloads() async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = json.encode(_downloads.map((e) => e.toJson()).toList());

    await prefs.setString('downloaded_items', jsonString);
  }

  // ============================================================
  // Get Available Qualities
  // ============================================================

  Future<List<VideoQuality>> getVideoQualities(int contentId) async {
    final downloadUrl = await _downloadRepo.getDownloadLink(contentId);

    if (downloadUrl == null) {
      throw Exception('Failed to get download link');
    }

    return _videoService.getAvailableQualities(url: downloadUrl);
  }

  // ============================================================
  // Start Download
  // ============================================================

  Future<void> startDownload({
    required int contentId,

    required String title,

    required String thumbnailUrl,

    required int durationSeconds,

    /// مثال:
    /// 360p
    /// 480p
    /// 720p
    /// 1080p
    ///
    /// إذا كانت null يتم اختيار أعلى جودة
    String? quality,

    int courseId = 0,

    String courseTitle = '',
  }) async {
    // ----------------------------------------------------------
    // التحقق من وجود التحميل
    // ----------------------------------------------------------

    final existingItem = _downloads
        .where((d) => d.contentId == contentId)
        .firstOrNull;

    if (existingItem != null) {
      debugPrint('⚠️ Download already exists');

      return;
    }

    // ----------------------------------------------------------
    // الحصول على رابط الفيديو
    // ----------------------------------------------------------

    final downloadUrl = await _downloadRepo.getDownloadLink(contentId);

    if (downloadUrl == null) {
      throw Exception('Failed to get download link');
    }

    // ----------------------------------------------------------
    // العنصر
    // ----------------------------------------------------------

    final item = DownloadItem(
      contentId: contentId,

      title: title,

      thumbnailUrl: thumbnailUrl,

      durationSeconds: durationSeconds,

      downloadUrl: downloadUrl,

      quality: quality ?? 'Auto',

      courseId: courseId,

      courseTitle: courseTitle,

      isDownloading: true,
    );

    _downloads.add(item);

    notifyListeners();

    try {
      // --------------------------------------------------------
      // بدء التحميل
      // --------------------------------------------------------

      final localPath = await _videoService.downloadVideo(
        url: downloadUrl,

        contentId: contentId,

        quality: quality,

        onProgress: (progress, totalBytes, downloadedBytes, message) {
          item.progress = progress;

          item.totalBytes = totalBytes;

          item.downloadedBytes = downloadedBytes;

          item.progressMessage = message;

          notifyListeners();
        },
      );

      // --------------------------------------------------------
      // نجاح
      // --------------------------------------------------------

      if (localPath != null && localPath.isNotEmpty) {
        item.isDownloading = false;

        item.isCompleted = true;

        item.progress = 1.0;

        item.progressMessage = 'Completed';

        item.localPath = localPath;

        await _saveDownloads();

        notifyListeners();

        debugPrint('✅ Download completed');

        debugPrint('📁 $localPath');
      } else {
        throw Exception('Download failed');
      }
    } catch (e) {
      debugPrint('❌ Download error: $e');

      _downloads.remove(item);

      notifyListeners();

      rethrow;
    }
  }

  // ============================================================
  // Remove Download
  // ============================================================

  void removeDownload(int contentId) {
    final item = _downloads.where((d) => d.contentId == contentId).firstOrNull;

    if (item != null && item.localPath != null) {
      try {
        final file = File(item.localPath!);

        final dir = file.parent;

        if (dir.existsSync()) {
          dir.deleteSync(recursive: true);
        }
      } catch (e) {
        debugPrint('❌ Delete error: $e');
      }
    }

    _downloads.removeWhere((d) => d.contentId == contentId);

    _saveDownloads();

    notifyListeners();
  }

  // ============================================================
  // Offline
  // ============================================================

  void toggleOfflineMode(bool value) {
    _offlineMode = value;

    notifyListeners();
  }

  // ============================================================
  // Is Downloaded
  // ============================================================

  bool isDownloaded(int contentId) {
    return _downloads.any((d) => d.contentId == contentId && d.isCompleted);
  }

  // ============================================================
  // Is Downloading
  // ============================================================

  bool isDownloading(int contentId) {
    return _downloads.any((d) => d.contentId == contentId && d.isDownloading);
  }

  // ============================================================
  // Local Path
  // ============================================================

  String? getLocalPath(int contentId) {
    final item = _downloads.cast<DownloadItem?>().firstWhere(
      (d) => d?.contentId == contentId && d?.isCompleted == true,
      orElse: () => null,
    );

    return item?.localPath;
  }

  // ============================================================
  // Course Downloads
  // ============================================================

  List<DownloadItem> getDownloadsForCourse(String courseTitle) {
    return _downloads.where((d) => d.courseTitle == courseTitle).toList();
  }

  @override
  void dispose() {
    _serverCheckTimer?.cancel();

    super.dispose();
  }
}
