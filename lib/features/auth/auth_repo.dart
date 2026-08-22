import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/Models/Auth/auth_responde.dart';
import 'package:learnova/core/network/api_exceptions.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class AuthRepo {
  ApiServices apiServices = ApiServices();

  Future<AuthRespond?> postAuth({
    required String first_name,
    required String last_name,
    required String phone,
    required String date_of_birth,
    required String education_level,
    required String email,
    required String password,
    required String password_confirmation,
    Uint8List? imageBytes,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "first_name": first_name,
        "last_name": last_name,
        "phone": phone,
        "date_of_birth": date_of_birth,
        "education_level": education_level,
        "email": email,
        "password": password,
        "password_confirmation": password_confirmation,
      });

      if (imageBytes != null && imageBytes.isNotEmpty) {
        formData.files.add(
          MapEntry(
            "avatar",
            MultipartFile.fromBytes(imageBytes, filename: 'avatar.jpg'),
          ),
        );
      }

      final response = await apiServices.post('register', formData);
      // ✅ response هو Map (apiServices.post يرجع response.data)
      return AuthRespond.fromJson(response);
    } on DioException catch (e) {
      debugPrint('❌ DioException in postAuth: ${ApiExceptions.handeError(e)}');
    } catch (e) {
      debugPrint('❌ Unexpected error in postAuth: $e');
    }
    return null;
  }

  Future<AuthRespond?> verifyOtp({
    required String first_name,
    required String last_name,
    required String phone,
    required String date_of_birth,
    required String education_level,
    required String email,
    required String password,
    required String password_confirmed,
    required String otp,
    Uint8List? imageBytes,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "first_name": first_name,
        "last_name": last_name,
        "phone": phone,
        "date_of_birth": date_of_birth,
        "education_level": education_level,
        "email": email,
        "password": password,
        "password_confirmed": password_confirmed,
      });

      if (imageBytes != null && imageBytes.isNotEmpty) {
        formData.files.add(
          MapEntry(
            "avatar",
            MultipartFile.fromBytes(imageBytes, filename: 'avatar.jpg'),
          ),
        );
      }

      final response = await apiServices.post(
        'verify-otp',
        formData,
        queryParameters: {"email": email, "otp_code": otp},
      );

      // ✅ response هو Map
      final authRespond = AuthRespond.fromJson(response);
      if (authRespond.token != null) {
        await PrefHelper.saveToken(authRespond.token!);
      }
      return authRespond;
    } on DioException catch (e) {
      debugPrint('❌ DioException in verifyOtp: ${ApiExceptions.handeError(e)}');
    } catch (e) {
      debugPrint('❌ Unexpected error in verifyOtp: $e');
    }
    return null;
  }

  Future<bool> forgotPassword(String email) async {
    try {
      final result = await apiServices.post(
        'forgot-password',
        null, // لا يوجد body
        queryParameters: {'email': email},
      );
      // result['status'] == 200
      return result['status'] == 200;
    } catch (e) {
      rethrow;
    }
  }

  // 2️⃣ التحقق من OTP
  Future<bool> checkForgotOtp(String email, String otp) async {
    try {
      final result = await apiServices.post(
        'check-forgot-otp',
        null,
        queryParameters: {'email': email, 'otp_code': otp},
      );
      return result['status'] == 200;
    } catch (e) {
      rethrow;
    }
  }

  // 3️⃣ إعادة تعيين كلمة المرور
  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final result = await apiServices.post(
        'reset-password',
        null,
        queryParameters: {
          'email': email,
          'otp_code': otp,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
      return result['status'] == 200;
    } catch (e) {
      rethrow;
    }
  }
}
