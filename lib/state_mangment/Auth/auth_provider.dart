import 'package:flutter/material.dart';
import 'package:learnova/Models/Auth/user.dart';

class AuthProvider extends ChangeNotifier {
  UserModel userModel = UserModel(
    id: 1,
    firstName: '',
    lastName: '',
    fullName: '',
    email: '',
    phone: '123',
    dateOfBirth: '',
    educationLevel: '',
  );
  late String password;
  late String confirmPassword;

  String? _token;

  String? get token => _token;

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  void setInformations(UserModel userModel, String password) {
    this.userModel = userModel;
    this.password = password;
    confirmPassword = password;
    if (userModel.token != null && userModel.token!.isNotEmpty) {
      _token = userModel.token;
    }
    notifyListeners();
  }

  String? getToken() {
    return _token ?? userModel.token;
  }

  void setUser(UserModel user) {
    userModel = user;
    if (user.token != null && user.token!.isNotEmpty) {
      _token = user.token;
    }
    notifyListeners();
  }
}
