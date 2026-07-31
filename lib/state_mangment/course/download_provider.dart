import 'package:flutter/material.dart';

class CourseDownloadModel {
  final String title;
  final String imageUrl;
  final int lessonsOfflineCount;
  final String size;
  final double spacePercentage;

  CourseDownloadModel({
    required this.title,
    required this.imageUrl,
    required this.lessonsOfflineCount,
    required this.size,
    required this.spacePercentage,
  });
}

class DownloadScreenProvider extends ChangeNotifier {
  bool _isOfflineMode = true;
  int _selectedBottomNavIndex = 1; // 1 = Learning

  bool get isOfflineMode => _isOfflineMode;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;

  final List<CourseDownloadModel> _downloadedCourses = [
    CourseDownloadModel(
      title: 'Advanced Neuro-\nLinguistics',
      imageUrl:
          'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=150',
      lessonsOfflineCount: 5,
      size: '424 MB',
      spacePercentage: 0.15,
    ),
    CourseDownloadModel(
      title: 'Data Science for\nLeaders',
      imageUrl:
          'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=150',
      lessonsOfflineCount: 3,
      size: '289 MB',
      spacePercentage: 0.08,
    ),
  ];

  List<CourseDownloadModel> get downloadedCourses => _downloadedCourses;

  void toggleOfflineMode(bool value) {
    _isOfflineMode = value;
    notifyListeners();
  }

  void setBottomNavIndex(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }
}
