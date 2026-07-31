import 'package:flutter/material.dart';

class LessonDownloadModel {
  final String id;
  final String title;
  final String duration;
  final String size;
  final String thumbnailUrl;

  LessonDownloadModel({
    required this.id,
    required this.title,
    required this.duration,
    required this.size,
    required this.thumbnailUrl,
  });
}

class CourseDownloadProvider extends ChangeNotifier {
  final String _courseTitle = "Advanced Neuro-Linguistics";
  final String _freeSpace = "4.2 GB Free on Device";

  String get courseTitle => _courseTitle;
  String get freeSpace => _freeSpace;

  final List<LessonDownloadModel> _downloadedLessons = [
    LessonDownloadModel(
      id: '1',
      title: '01. Neural\nFoundations',
      duration: '15 mins',
      size: '124 MB',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=300',
    ),
    LessonDownloadModel(
      id: '2',
      title: '02. Cognitive\nRestructuring',
      duration: '22 mins',
      size: '185 MB',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1507413245164-6160d8298b31?w=300',
    ),
    LessonDownloadModel(
      id: '3',
      title: '03. Pattern\nRecognition',
      duration: '18 mins',
      size: '142 MB',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1559757175-5700dde675bc?w=300',
    ),
    LessonDownloadModel(
      id: '4',
      title: '04. Advanced\nSyntax Models',
      duration: '28 mins',
      size: '231 MB',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1524178232363-1fb2b075b655?w=300',
    ),
  ];

  List<LessonDownloadModel> get downloadedLessons => _downloadedLessons;

  // لحساب إجمالي حجم الدروس المحملة بالـ MB
  int get totalSizeMB {
    int total = 0;
    for (var lesson in _downloadedLessons) {
      final sizeNum =
          int.tryParse(lesson.size.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      total += sizeNum;
    }
    return total;
  }

  void removeLesson(String id) {
    _downloadedLessons.removeWhere((lesson) => lesson.id == id);
    notifyListeners();
  }

  void clearAllDownloads() {
    _downloadedLessons.clear();
    notifyListeners();
  }
}
