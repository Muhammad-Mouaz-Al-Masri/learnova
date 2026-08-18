// lib/Models/courses/course.dart

import 'package:learnova/Models/courses/section_model.dart';

class Course {
  final int id;
  final String title;
  final String description;
  final String courseType;
  final String publishType;
  final String navigationType;
  final String price;
  final String status;
  final bool isPublished;

  final List<int> categoryIds;
  final List<String> categoryNames;

  final String startDate;
  final String endDate;

  final int certificateAttendanceThreshold;
  final String coverImage;

  final bool isEnrolled;

  // عدد الطلاب المسجلين في الكورس
  final int enrolledStudentsCount;

  // إجمالي مدة الكورس بالدقائق
  final double totalMinutes;

  final Teacher teacher;

  // معلومات التقييم
  final CourseRating rating;

  // معلومات السعر والخصم
  final CoursePricing pricing;

  // مؤشرات تفاعل الطلاب
  final InteractionIndicators interactionIndicators;

  // أقسام الكورس
  final List<SectionModel> sections;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.courseType,
    required this.publishType,
    required this.navigationType,
    required this.price,
    required this.status,
    required this.isPublished,
    required this.categoryIds,
    required this.categoryNames,
    required this.startDate,
    required this.endDate,
    required this.certificateAttendanceThreshold,
    required this.coverImage,
    required this.isEnrolled,
    required this.enrolledStudentsCount,
    required this.totalMinutes,
    required this.teacher,
    required this.rating,
    required this.pricing,
    required this.interactionIndicators,
    required this.sections,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: (json['id'] as num?)?.toInt() ?? 0,

      title: json['title']?.toString() ?? '',

      description: json['description']?.toString() ?? '',

      courseType: json['course_type']?.toString() ?? '',

      publishType: json['publish_type']?.toString() ?? '',

      navigationType: json['navigation_type']?.toString() ?? '',

      price: json['price']?.toString() ?? '',

      status: json['status']?.toString() ?? '',

      isPublished: _parseBool(json['is_published']),

      // --------------------------------------------------
      // Categories
      // --------------------------------------------------
      categoryIds:
          (json['categories'] as List<dynamic>?)?.map((e) {
            if (e is Map<String, dynamic>) {
              return (e['id'] as num?)?.toInt() ?? 0;
            }

            return e is num ? e.toInt() : 0;
          }).toList() ??
          [],

      categoryNames:
          (json['categories'] as List<dynamic>?)?.map((e) {
            if (e is Map<String, dynamic>) {
              return e['name']?.toString() ?? '';
            }

            return e.toString();
          }).toList() ??
          [],

      // --------------------------------------------------
      // Dates
      // --------------------------------------------------
      startDate: json['start_date']?.toString() ?? '',

      endDate: json['end_date']?.toString() ?? '',

      // --------------------------------------------------
      // Certificate
      // --------------------------------------------------
      certificateAttendanceThreshold:
          (json['certificate_attendance_threshold'] as num?)?.toInt() ?? 0,

      // --------------------------------------------------
      // Cover
      // --------------------------------------------------
      coverImage: json['cover_image']?.toString() ?? '',

      // --------------------------------------------------
      // Enrollment
      // --------------------------------------------------
      isEnrolled: _parseBool(json['is_enrolled']),

      // --------------------------------------------------
      // عدد الطلاب
      // --------------------------------------------------
      enrolledStudentsCount:
          (json['enrolled_students_count'] as num?)?.toInt() ?? 0,

      // --------------------------------------------------
      // مدة الكورس
      // --------------------------------------------------
      totalMinutes: (json['total_minutes'] as num?)?.toDouble() ?? 0.0,

      // --------------------------------------------------
      // Teacher
      // --------------------------------------------------
      teacher: Teacher.fromJson(
        json['teacher'] is Map<String, dynamic>
            ? json['teacher'] as Map<String, dynamic>
            : {},
      ),

      // --------------------------------------------------
      // Rating
      // --------------------------------------------------
      rating: CourseRating.fromJson(
        json['rating'] is Map<String, dynamic>
            ? json['rating'] as Map<String, dynamic>
            : {},
      ),

      // --------------------------------------------------
      // Pricing
      // --------------------------------------------------
      pricing: CoursePricing.fromJson(
        json['pricing'] is Map<String, dynamic>
            ? json['pricing'] as Map<String, dynamic>
            : {},
      ),

      // --------------------------------------------------
      // Interaction Indicators
      // --------------------------------------------------
      interactionIndicators: InteractionIndicators.fromJson(
        json['interaction_indicators'] is Map<String, dynamic>
            ? json['interaction_indicators'] as Map<String, dynamic>
            : {},
      ),

      // --------------------------------------------------
      // Sections
      // --------------------------------------------------
      sections:
          (json['sections'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => SectionModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is num) {
      return value != 0;
    }

    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }

    return false;
  }
}

// ==========================================================
// Teacher
// ==========================================================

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
      id: (json['id'] as num?)?.toInt() ?? 0,

      firstName: json['first_name']?.toString() ?? '',

      lastName: json['last_name']?.toString() ?? '',

      fullName: json['full_name']?.toString() ?? '',

      email: json['email']?.toString() ?? '',

      phone: json['phone']?.toString() ?? '',

      dateOfBirth: json['date_of_birth']?.toString() ?? '',

      educationLevel: json['education_level']?.toString() ?? '',

      avatarUrl: json['avatar_url']?.toString() ?? '',
    );
  }
}

// ==========================================================
// Course Rating
// ==========================================================

class CourseRating {
  final double average;
  final int count;

  CourseRating({required this.average, required this.count});

  factory CourseRating.fromJson(Map<String, dynamic> json) {
    return CourseRating(
      average: (json['average'] as num?)?.toDouble() ?? 0.0,

      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

// ==========================================================
// Course Pricing
// ==========================================================

class CoursePricing {
  final double originalPrice;
  final double discountPercentage;
  final double finalPrice;
  final bool hasActiveDiscount;

  CoursePricing({
    required this.originalPrice,
    required this.discountPercentage,
    required this.finalPrice,
    required this.hasActiveDiscount,
  });

  factory CoursePricing.fromJson(Map<String, dynamic> json) {
    return CoursePricing(
      originalPrice: (json['original_price'] as num?)?.toDouble() ?? 0.0,

      discountPercentage:
          (json['discount_percentage'] as num?)?.toDouble() ?? 0.0,

      finalPrice: (json['final_price'] as num?)?.toDouble() ?? 0.0,

      hasActiveDiscount: Course._parseBool(json['has_active_discount']),
    );
  }
}

// ==========================================================
// Interaction Indicators
// ==========================================================

class InteractionIndicators {
  final String chatActivity;
  final String responseSpeed;

  InteractionIndicators({
    required this.chatActivity,
    required this.responseSpeed,
  });

  factory InteractionIndicators.fromJson(Map<String, dynamic> json) {
    return InteractionIndicators(
      chatActivity: json['chat_activity']?.toString() ?? '',

      responseSpeed: json['response_speed']?.toString() ?? '',
    );
  }
}
