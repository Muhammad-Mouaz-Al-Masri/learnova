import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/Models/Auth/user.dart';
import 'package:learnova/core/network/api_exceptions.dart';
import 'package:learnova/core/network/api_services.dart';

class LoginProvider extends ChangeNotifier {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  ApiServices apiServices = ApiServices();
  bool obscurePassword = true;
  bool loginSuccessful = false;
  String? errorMessage; // ✅ لعرض الأخطاء
  late UserModel user;

  // ✅ دالة تبديل إظهار كلمة المرور
  void togglePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  Future<UserModel?> logIn(String email, String password) async {
    try {
      Response response = await apiServices.post(
        'login',
        null,
        queryParameters: {'email': email, 'password': password},
      );

      user = UserModel.fromJson(response.data['data']['user_information']);
      loginSuccessful = true;
      errorMessage = null; // مسح أي خطأ سابق
      notifyListeners();
      return user;
    } on DioException catch (e) {
      ApiExceptions.handeError(e);
      errorMessage = 'Invalid email or password. Please try again.';
      notifyListeners();
    } catch (e) {
      errorMessage = 'An unexpected error occurred.';
      notifyListeners();
    }
    return null;
  }

  String getPassword() {
    return passwordController.text;
  }

  UserModel getUserModel() {
    return user;
  }
}
