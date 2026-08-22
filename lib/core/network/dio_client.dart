import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class DioClient {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl, // ✅
      headers: {
        "Content-Type": 'application/json',
        "Accept": 'application/json',
      },
    ),
  );

  DioClient() {
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: true,
        error: true,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final path = options.path;
          debugPrint('🌐 Request to: $path');

          final isPublic = _isPublicPath(path);

          if (isPublic) {
            debugPrint('🔓 Public endpoint, no token sent');
          } else {
            final token = await PrefHelper.getToken();
            debugPrint('🔐 Token from storage: $token');

            if (token != null && token.isNotEmpty && token != "null") {
              options.headers["Authorization"] = 'Bearer $token';
              debugPrint('✅ Authorization header added');
            } else {
              debugPrint('⛔ No valid token found');
            }
          }

          return handler.next(options);
        },
      ),
    );
  }

  bool _isPublicPath(String path) {
    if (path == 'login' ||
        path == 'register' ||
        path == 'forgot-password' ||
        path == 'check-forgot-otp' ||
        path == 'reset-password') {
      return true;
    }

    if (path == 'student/categories' || path == 'student/courses') {
      return true;
    }
    if (RegExp(r'^student\/courses\/category\/\d+$').hasMatch(path)) {
      return true;
    }
    if (RegExp(r'^courses\/\d+\/reviews$').hasMatch(path)) {
      return true;
    }
    return false;
  }

  Dio getDio() => _dio;
}
