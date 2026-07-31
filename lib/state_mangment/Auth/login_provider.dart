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
  late UserModel user;
  Future<UserModel?> logIn(String email, String password) async {
    try {
      Response response = await apiServices.post(
        'login',
        null,
        queryParameters: {'email': email, 'password': password},
      );
      bool isLoading = false;
      print('i am in logIn ');
      print('i am in logIn ');
      print('i am in logIn ');
      print('i am in logIn ');
      print('i am in logIn ');
      print(response.data);
      print(response.data);
      print(response.data);
      print(response.data);

      user = UserModel.fromJson(
        response.data['data']['user_information'],
      ); // ✅ صحيح
      loginSuccessful = true;
      print(user.fullName);
      print(user.lastName);
      print(user.phone);
      print(user.fullName);

      return user;
    } on DioException catch (e) {
      ApiExceptions.handeError(e);
    }
    bool obscurePassword = false;

    notifyListeners();
    return null;
  }

  String getPassword() {
    notifyListeners();
    return passwordController.text;
  }

  UserModel getUserModel() {
    notifyListeners();
    return user;
  }
}
