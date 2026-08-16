import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnova/Models/Auth/user.dart';
import 'package:learnova/core/network/api_exceptions.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/screens/Home/home_screen.dart';

class LoginProvider extends ChangeNotifier {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  ApiServices apiServices = ApiServices();
  bool obscurePassword = true;
  bool loginSuccessful = false;
  String? errorMessage;
  UserModel? user;

  void togglePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  Future<UserModel?> logIn(String email, String password) async {
    try {
      // ✅ apiServices.post يرجع Map
      final result = await apiServices.post(
        'login',
        null,
        queryParameters: {'email': email, 'password': password},
      );

      // ✅ الوصول الآمن
      final data = result['data'] as Map<String, dynamic>? ?? {};
      final userInfo = data['user_information'] as Map<String, dynamic>? ?? {};

      if (userInfo.isNotEmpty) {
        user = UserModel.fromJson(userInfo);
        loginSuccessful = true;
        errorMessage = null;
        notifyListeners();
        return user;
      } else {
        loginSuccessful = false;
        errorMessage = 'Invalid email or password. Please try again.';
        notifyListeners();
      }
    } on DioException catch (e) {
      errorMessage = 'Invalid email or password. Please try again.';
      debugPrint('❌ Login error: ${ApiExceptions.handeError(e)}');
      notifyListeners();
    } catch (e) {
      errorMessage = 'An unexpected error occurred.';
      debugPrint('❌ Login unexpected error: $e');
      notifyListeners();
    }
    return null;
  }

  String getPassword() {
    return passwordController.text;
  }

  Future<void> _continueAsGuest(BuildContext context) async {
    await PrefHelper.setGuestMode(true);
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  UserModel? getUserModel() {
    return user;
  }
}
