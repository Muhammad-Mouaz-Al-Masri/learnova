// lib/features/HomePage/courses/download_repo.dart
import 'package:learnova/core/network/api_services.dart';

class DownloadRepo {
  final ApiServices _api = ApiServices();

  Future<String?> getDownloadLink(int contentId) async {
    try {
      final result = await _api.get('download-link/$contentId');
      return result['data']['download_url'];
    } catch (e) {
      return null;
    }
  }
}
