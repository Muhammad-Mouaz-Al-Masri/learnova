import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/core/network/api_exceptions.dart';
import 'package:learnova/core/network/dio_client.dart';

class ApiServices {
  final Dio _dioWithoutToken = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl, // ✅
      headers: {"Content-Type": 'application/json'},
    ),
  );

  Future<dynamic> getWithoutToken(String endpoint) async {
    try {
      final response = await _dioWithoutToken.get(endpoint);
      return response.data;
    } on DioException catch (e) {
      throw Exception(ApiExceptions.handeError(e));
    }
  }

  final DioClient _dioClient = DioClient();

  Future<dynamic> get(String endpoint) async {
    try {
      final response = await _dioClient.getDio().get(endpoint);
      return response.data;
    } on DioException catch (e) {
      throw Exception(ApiExceptions.handeError(e));
    }
  }

  Future<dynamic> post(
    String endpoint,
    var body, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dioClient.getDio().post(
        endpoint,
        data: body,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('❌ POST failed: ${ApiExceptions.handeError(e)}');
      throw Exception(ApiExceptions.handeError(e));
    }
  }

  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dioClient.getDio().put(
        endpoint,
        data: body,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(ApiExceptions.handeError(e));
    }
  }

  Future<dynamic> delet(String endpoint, [Map<String, dynamic>? body]) async {
    try {
      final response = await _dioClient.getDio().delete(
        endpoint,
        data: body ?? {},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(ApiExceptions.handeError(e));
    }
  }
}