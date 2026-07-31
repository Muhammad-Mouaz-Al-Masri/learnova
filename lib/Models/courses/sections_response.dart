import 'section_model.dart';

class SectionsResponse {
  final int status;
  final String message;
  final List<SectionModel> sections;

  SectionsResponse({
    required this.status,
    required this.message,
    required this.sections,
  });

  factory SectionsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>? ?? [];
    final sections = data.map((s) => SectionModel.fromJson(s)).toList();
    return SectionsResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      sections: sections,
    );
  }
}