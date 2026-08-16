// lib/features/HomePage/courses/download_repo.dart

import 'package:flutter/material.dart';
import 'package:learnova/core/network/api_services.dart';

class DownloadRepo {
  final ApiServices _api = ApiServices();

  /// جلب رابط التحميل المؤقت من الباك إند
  /// [contentId] هو معرف محتوى الفيديو (lesson_content id) وليس معرف الدرس
  Future<String?> getDownloadLink(int contentId) async {
    try {
      final result = await _api.get('download-link/$contentId');
      // الرد يكون مثل:
      // { "status": 200, "data": { "download_url": "https://...", "expires_in": "2 hours" } }
      return result['data']['download_url'] as String?;
    } catch (e) {
      debugPrint('❌ DownloadRepo error: $e');
      return null;
    }
  }
}
