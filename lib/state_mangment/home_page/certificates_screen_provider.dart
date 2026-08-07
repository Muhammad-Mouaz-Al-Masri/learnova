import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/certificate_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class CertificatesScreenProvider extends ChangeNotifier {
  final ApiServices _api = ApiServices();
/*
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

  Future<void> fetchCertificates() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.get('student/certificates');
      final data = result['data'];
      _studentName = data['student_name'] ?? '';
      _totalEarned = data['certificates_count'] ?? 0;
      final List<dynamic> certsJson = data['certificates'] ?? [];
      _certificates = certsJson
          .map((e) => CertificateModel.fromJson(e as Map<String, dynamic>))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحميل صورة المعاينة من ملف PDF – طريقة آمنة ومضمونة
  Future<void> loadCertificateImage(CertificateModel cert) async {
    if (cert.imageBytes != null || cert.isLoadingImage) return;

    cert.isLoadingImage = true;
    notifyListeners();

    try {
      // 1. تحميل PDF إلى ملف مؤقت
      final dio = Dio();
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/cert_${cert.id}.pdf';

      final file = File(filePath);
      if (!await file.exists()) {
        await dio.download(cert.downloadUrl, filePath);
      }

      // 2. فتح المستند باستخدام pdfx المحددة بـ prefix
      final document = await pdfx.PdfDocument.openFile(filePath);

      // 3. استخراج الصفحة الأولى كصورة
      final page = await document.getPage(1);
      final pageImage = await page.render(
        width: page.width * 2, // مضاعفة الدقة للحصول على جودة أعلى
        height: page.height * 2,
        format: pdfx.PdfPageImageFormat.png,
      );
      await page.close();
      await document.close();

      // 4. الحصول على البايتات المباشرة للصورة
      if (pageImage != null) {
        cert.imageBytes = pageImage.bytes;
      }
    } catch (e) {
      debugPrint('Error loading certificate image: $e');
    } finally {
      cert.isLoadingImage = false;
      notifyListeners();
    }
  }*/
}
