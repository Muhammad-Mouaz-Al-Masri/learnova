import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/certificate_model.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/widgets/loading_widget.dart'; // ✅ استيراد withMinimumLoading

class CertificatesScreenProvider extends ChangeNotifier {
  final ApiServices _api = ApiServices();

  bool _isLoading = false;
  String? _error;
  String _studentName = '';
  int _totalEarned = 0;
  List<CertificateModel> _certificates = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get studentName => _studentName;
  int get totalEarned => _totalEarned;
  List<CertificateModel> get certificates => _certificates;

  String get lastCompleted {
    if (_certificates.isEmpty) return '-';
    final latest = _certificates.first;
    try {
      final date = DateTime.parse(latest.issuedAt);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return latest.issuedAt;
    }
  }

  String get topCategory => '-';
  String get learningHours => '-';

  CertificatesScreenProvider() {
    fetchCertificates();
  }

  // ✅ إضافة withMinimumLoading لضمان ظهور التحميل لمدة ثانيتين
  Future<void> fetchCertificates() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await withMinimumLoading(() async {
        final token = await PrefHelper.getToken();
        debugPrint('🔑 Token for certificates: $token');

        final result = await _api.get('student/certificates');
        debugPrint('✅ Certificates response: $result');

        final data = result['data'];
        _studentName = data['student_name'] ?? '';
        _totalEarned = data['certificates_count'] ?? 0;
        final List<dynamic> certsJson = data['certificates'] ?? [];
        _certificates = certsJson
            .map((e) => CertificateModel.fromJson(e as Map<String, dynamic>))
            .toList();

        debugPrint('📊 Certificates loaded: ${_certificates.length}');
        debugPrint('👤 Student: $_studentName');
        debugPrint('🏆 Total: $_totalEarned');
      }());

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Certificates error: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
