// lib/Models/certificates/certificate_model.dart
import 'dart:typed_data';

class CertificateModel {
  final int id;
  final String courseTitle;
  final String issuedAt;
  final String downloadUrl;
  Uint8List? imageBytes; // صورة المعاينة
  bool isLoadingImage; // مؤشر التحميل

  CertificateModel({
    required this.id,
    required this.courseTitle,
    required this.issuedAt,
    required this.downloadUrl,
    this.imageBytes,
    this.isLoadingImage = false,
  });

  factory CertificateModel.fromJson(Map<String, dynamic> json) {
    return CertificateModel(
      id: json['id'],
      courseTitle: json['course_title'] ?? '',
      issuedAt: json['issued_at'] ?? '',
      downloadUrl: json['download_url'] ?? '',
    );
  }
}
