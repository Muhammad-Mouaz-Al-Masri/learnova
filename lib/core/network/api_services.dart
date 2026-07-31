import 'package:dio/dio.dart';
import 'package:learnova/core/network/api_exceptions.dart';
import 'package:learnova/core/network/dio_client.dart';

class ApiServices {
  final Dio _dioWithoutToken = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000/api/',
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

  ///GET
  Future<dynamic> get(String endpoint) async {
    try {
      final response = await _dioClient.getDio().get(endpoint);
      return response.data; // سيكون Map أو List
    } on DioException catch (e) {
      // ❌ لا تُرجع ApiError، بل ارمِ استثناءً مباشرة
      throw Exception(ApiExceptions.handeError(e));
    }
  }

  ///POST
  Future<dynamic> post(
    String endpoint,
    var body, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dioClient.getDio().post(
        endpoint,
        data: body,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      print(ApiExceptions.handeError(e));
    }
  }

  ///PUT

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await _dioClient.getDio().put(endpoint, data: body);
      return response.data;
    } on DioException catch (e) {
      return ApiExceptions.handeError(e);
    }
  }

  Future<dynamic> delet(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await _dioClient.getDio().delete(endpoint, data: body);
      return response.data;
    } on DioException catch (e) {
      return ApiExceptions.handeError(e);
    }
  }
}
