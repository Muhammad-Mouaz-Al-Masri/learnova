import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:learnova/core/utils/video_download_service.dart';
import 'package:learnova/features/HomePage/courses/download_repo.dart'
    hide VideoDownloadService;
import 'package:shared_preferences/shared_preferences.dart';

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
  final List<DownloadItem> _downloads = [];
  bool _offlineMode = false;

  List<DownloadItem> get downloads => _downloads;
  bool get offlineMode => _offlineMode;

  DownloadManagerProvider() {
    _loadSavedDownloads();
  }

  Future<void> _loadSavedDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('downloaded_items');
    if (jsonString != null) {
      final List<dynamic> list = json.decode(jsonString);
      _downloads.clear();
      for (var item in list) {
        _downloads.add(DownloadItem.fromJson(item));
      }
      notifyListeners();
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
    if (_downloads.any((d) => d.contentId == contentId)) return;

    final downloadUrl = await _downloadRepo.getDownloadLink(contentId);
    if (downloadUrl == null) throw Exception('Failed to get download link');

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
        onProgress: (progress) {
          item.progress = progress;
          notifyListeners();
        },
      );
      if (localPath != null) {
        item.isDownloading = false;
        item.isCompleted = true;
        item.progress = 1.0;
        item.localPath = localPath;
        await _saveDownloads();
        notifyListeners();
      } else {
        throw Exception('Download failed - no local path');
      }
    } catch (e) {
      _downloads.remove(item);
      notifyListeners();
      rethrow;
    }
  }

  void removeDownload(int contentId) {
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

  String? getLocalPath(int contentId) {
    final item = _downloads.cast<DownloadItem?>().firstWhere(
      (d) => d?.contentId == contentId && d?.isCompleted == true,
      orElse: () => null,
    );
    return item?.localPath;
  }
}
