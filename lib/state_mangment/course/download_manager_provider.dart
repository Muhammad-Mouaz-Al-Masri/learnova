import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart'; // ✅ رابط مركزي
import 'package:learnova/core/utils/video_download_service.dart';
import 'package:learnova/features/HomePage/courses/download_repo.dart'
    hide VideoDownloadService;
import 'package:learnova/features/HomePage/courses/progress_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

class DownloadItem {
  final int contentId;
  final int courseId;
  final String title;
  final String courseTitle;
  final String thumbnailUrl;
  final int durationSeconds;
  String downloadUrl;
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
    this.progress = 0.0,
    this.isCompleted = false,
    this.isDownloading = false,
    this.localPath,
    this.totalBytes,
    this.downloadedBytes,
    this.progressMessage,
  });

  Map<String, dynamic> toJson() => {
    'contentId': contentId,
    'courseId': courseId,
    'title': title,
    'courseTitle': courseTitle,
    'thumbnailUrl': thumbnailUrl,
    'durationSeconds': durationSeconds,
    'downloadUrl': downloadUrl,
    'isCompleted': isCompleted,
    'localPath': localPath,
  };

  factory DownloadItem.fromJson(Map<String, dynamic> json) => DownloadItem(
    contentId: json['contentId'],
    courseId: json['courseId'] ?? 0,
    title: json['title'] ?? '',
    courseTitle: json['courseTitle'] ?? '',
    thumbnailUrl: json['thumbnailUrl'] ?? '',
    durationSeconds: json['durationSeconds'] ?? 0,
    downloadUrl: json['downloadUrl'] ?? '',
    isCompleted: json['isCompleted'] ?? false,
    localPath: json['localPath'],
  );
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

  Future<void> _checkConnectivity() async {
    try {
      final result = await Connectivity().checkConnectivity();
      _isOnline = result != ConnectivityResult.none;
      debugPrint('🔍 Connectivity: $_isOnline');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Connectivity check error: $e');
    }
  }

  void _listenToConnectivity() {
    try {
      Connectivity().onConnectivityChanged.listen((result) async {
        _isOnline = result != ConnectivityResult.none;
        debugPrint('🔍 Connectivity changed: $_isOnline');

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
      final response = await dio.get(
        '${ApiConfig.baseUrl}student/categories', // ✅ رابط مركزي
      );

      _serverReachable = response.statusCode == 200;
      debugPrint('🔍 Server reachable: $_serverReachable (was: $wasReachable)');

      if (_serverReachable && !wasReachable) {
        debugPrint('🔄 Server is back - syncing...');
        await _syncProgress();
      }
    } catch (e) {
      _serverReachable = false;
      debugPrint('❌ Server not reachable: $e');
    }
    notifyListeners();
  }

  Future<void> _syncProgress() async {
    _isSyncingProgress = true;
    notifyListeners();

    try {
      await _progressRepo.syncPendingProgress();
      debugPrint('✅ Progress sync completed');
    } catch (e) {
      debugPrint('❌ Failed to sync progress: $e');
    } finally {
      _isSyncingProgress = false;
      notifyListeners();
    }
  }

  Future<void> syncProgressNow() async {
    if (_isSyncingProgress) return;
    await _syncProgress();
  }

  Future<void> _loadSavedDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('downloaded_items');
    if (jsonString != null) {
      final List<dynamic> list = json.decode(jsonString);
      _downloads.clear();
      for (var item in list) {
        final downloadItem = DownloadItem.fromJson(item);

        if (downloadItem.localPath != null &&
            downloadItem.localPath!.isNotEmpty) {
          final file = File(downloadItem.localPath!);
          if (!file.existsSync()) {
            debugPrint('🗑️ Removing invalid download: ${downloadItem.title}');
            continue;
          }
        }

        _downloads.add(downloadItem);
        debugPrint(
          '✅ Loaded download: ${downloadItem.title} - ${downloadItem.localPath}',
        );
      }
      notifyListeners();
      await _saveDownloads();
    }
  }

  Future<void> _saveDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(_downloads.map((e) => e.toJson()).toList());
    await prefs.setString('downloaded_items', jsonString);
  }

  Future<void> startDownload({
    required int contentId,
    required String title,
    required String thumbnailUrl,
    required int durationSeconds,
    int courseId = 0,
    String courseTitle = '',
  }) async {
    final existingItem = _downloads
        .where((d) => d.contentId == contentId)
        .firstOrNull;
    if (existingItem != null) {
      debugPrint('⚠️ Download already exists for contentId: $contentId');
      return;
    }

    debugPrint('🔍 Starting download for contentId: $contentId');

    final downloadUrl = await _downloadRepo.getDownloadLink(contentId);
    if (downloadUrl == null) {
      debugPrint('❌ Failed to get download link');
      throw Exception('Failed to get download link');
    }
    debugPrint('✅ Download URL: $downloadUrl');

    final item = DownloadItem(
      contentId: contentId,
      title: title,
      thumbnailUrl: thumbnailUrl,
      durationSeconds: durationSeconds,
      downloadUrl: downloadUrl,
      courseId: courseId,
      courseTitle: courseTitle,
      isDownloading: true,
    );
    _downloads.add(item);
    notifyListeners();

    try {
      final localPath = await _videoService.downloadVideo(
        url: downloadUrl,
        contentId: contentId,
        onProgress: (progress, totalBytes, downloadedBytes, message) {
          item.progress = progress;
          item.totalBytes = totalBytes;
          item.downloadedBytes = downloadedBytes;
          item.progressMessage = message;
          notifyListeners();
        },
      );

      debugPrint('🔍 localPath returned: $localPath');

      if (localPath != null && localPath.isNotEmpty) {
        item.isDownloading = false;
        item.isCompleted = true;
        item.progress = 1.0;
        item.progressMessage = 'Completed';
        item.localPath = localPath;
        await _saveDownloads();
        notifyListeners();
        debugPrint('✅ Download completed: $localPath');
      } else {
        debugPrint('❌ Download failed - no local path');
        throw Exception('Download failed - no local path');
      }
    } catch (e) {
      debugPrint('❌ Download error: $e');
      _downloads.remove(item);
      notifyListeners();
      rethrow;
    }
  }

  void removeDownload(int contentId) {
    final item = _downloads.where((d) => d.contentId == contentId).firstOrNull;
    if (item != null && item.localPath != null) {
      try {
        final file = File(item.localPath!);
        final dir = file.parent;
        if (dir.existsSync()) {
          dir.deleteSync(recursive: true);
          debugPrint('🗑️ Deleted folder: ${dir.path}');
        }
      } catch (e) {
        debugPrint('❌ Failed to delete folder: $e');
      }
    }
    _downloads.removeWhere((d) => d.contentId == contentId);
    _saveDownloads();
    notifyListeners();
  }

  void toggleOfflineMode(bool val) {
    _offlineMode = val;
    notifyListeners();
  }

  bool isDownloaded(int contentId) {
    return _downloads.any((d) => d.contentId == contentId && d.isCompleted);
  }

  bool isDownloading(int contentId) {
    return _downloads.any((d) => d.contentId == contentId && d.isDownloading);
  }

  String? getLocalPath(int contentId) {
    final item = _downloads.cast<DownloadItem?>().firstWhere(
      (d) => d?.contentId == contentId && d?.isCompleted == true,
      orElse: () => null,
    );
    return item?.localPath;
  }

  List<DownloadItem> getDownloadsForCourse(String courseTitle) {
    return _downloads.where((d) => d.courseTitle == courseTitle).toList();
  }

  @override
  void dispose() {
    _serverCheckTimer?.cancel();
    super.dispose();
  }
}
