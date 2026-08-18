import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class ProfileRepo {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ),
  );

  /// جلب بيانات البروفايل
  Future<Map<String, dynamic>> getProfile(int userId) async {
    final token = await PrefHelper.getToken();

    if (token == null) {
      throw Exception('Token not found');
    }

    final response = await _dio.get(
      'profile/$userId',
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    return response.data['data']['user_information'];
  }

  /// تحديث البروفايل ودعم رفع الصورة
  Future<Map<String, dynamic>> updateProfile({
    required int userId,
    String? phone,
    String? educationLevel,
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    File? avatarFile,
  }) async {
    final token = await PrefHelper.getToken();

    if (token == null) {
      throw Exception('Token not found');
    }

    final Map<String, dynamic> data = {};

    if (phone != null) {
      data['phone'] = phone;
    }

    if (educationLevel != null) {
      data['education_level'] = educationLevel;
    }

    if (firstName != null) {
      data['first_name'] = firstName;
    }

    if (lastName != null) {
      data['last_name'] = lastName;
    }

    if (dateOfBirth != null) {
      data['date_of_birth'] = dateOfBirth;
    }

    final FormData formData = FormData.fromMap(data);

    if (avatarFile != null) {
      formData.files.add(
        MapEntry(
          'avatar_url',
          await MultipartFile.fromFile(
            avatarFile.path,
            filename: avatarFile.uri.pathSegments.last,
          ),
        ),
      );
    }

    final response = await _dio.post(
      'profile/$userId',
      data: formData,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    print('STATUS: ${response.statusCode}');
    print('RESPONSE: ${response.data}');

    return response.data['data']['user_information'];
  }

  /// جلب رصيد المحفظة
  Future<double> getWalletBalance() async {
    final token = await PrefHelper.getToken();

    if (token == null) {
      throw Exception('Token not found');
    }

    final response = await _dio.get(
      'student/wallet/balance',
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    return double.tryParse(response.data['data']['balance'].toString()) ?? 0.0;
  }

  /// إنشاء / الحصول على محادثة الدعم
  Future<Map<String, dynamic>> createSupportConversation() async {
    final token = await PrefHelper.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token not found');
    }

    final response = await _dio.post(
      'conversations/support',
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      ),
    );

    debugPrint('🆘 Support response: ${response.data}');

    return Map<String, dynamic>.from(response.data['data']);
  }
}
