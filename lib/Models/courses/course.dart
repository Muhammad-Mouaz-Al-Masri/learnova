// lib/Models/courses/course.dart

import 'package:learnova/Models/courses/section_model.dart';

class Course {
  final int id;
  final String title;
  final String description;
  final String courseType;
  final String price;
  final String status;
  final List<int> categoryIds;
  final List<String> categoryNames;
  final String startDate;
  final String endDate;
  final int certificateAttendanceThreshold;
  final String coverImage;
  final Teacher teacher;
  final bool isEnrolled;
  final List<SectionModel> sections; // ✅ أضف هذا الحقل

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.courseType,
    required this.price,
    required this.status,
    required this.categoryIds,
    required this.categoryNames,
    required this.startDate,
    required this.endDate,
    required this.certificateAttendanceThreshold,
    required this.coverImage,
    required this.teacher,
    required this.isEnrolled,
    required this.sections, // ✅ أضف هذا في المُنشئ
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      courseType: json['course_type'] ?? '',
      price: (json['price'] ?? '').toString(),
      status: json['status'] ?? '',
      categoryIds:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => e is int ? e : 0)
              .toList() ??
          [],
      categoryNames:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      certificateAttendanceThreshold:
          json['certificate_attendance_threshold'] ?? 0,
      coverImage: json['cover_image'] ?? '',
      teacher: Teacher.fromJson(json['teacher'] ?? {}),
      isEnrolled: json['is_enrolled'] ?? false,
      sections:
          (json['sections'] as List<dynamic>?)
              ?.map((e) => SectionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [], // ✅ اقرأ الأقسام مباشرة
    );
  }
}

class Teacher {
  final int id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String educationLevel;
  final String avatarUrl;

  Teacher({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.educationLevel,
    required this.avatarUrl,
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      educationLevel: json['education_level'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
    );
  }
}
