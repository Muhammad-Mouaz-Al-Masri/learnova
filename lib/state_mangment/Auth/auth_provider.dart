import 'package:flutter/material.dart';
import 'package:learnova/Models/Auth/user.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? userModel; // ✅ nullable - لا قيمة وهمية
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
    return _token ?? userModel?.token;
  }

  void setUser(UserModel user) {
    userModel = user;
    if (user.token != null && user.token!.isNotEmpty) {
      _token = user.token;
    }
    notifyListeners();
  }

  // ✅ تحميل بيانات المستخدم من SharedPreferences
  Future<void> loadUserFromStorage() async {
    try {
      final token = await PrefHelper.getToken();
      final userId = await PrefHelper.getUserId();
      final fullName = await PrefHelper.getUserFullName();
      final email = await PrefHelper.getUserEmail();
      final phone = await PrefHelper.getUserPhone();
      final avatarUrl = await PrefHelper.getUserAvatar();

      debugPrint('========================================');
      debugPrint('🔍 Loading user from storage');
      debugPrint('========================================');
      debugPrint('🔑 Token: $token');
      debugPrint('🆔 User ID: $userId');
      debugPrint('📛 Full Name: $fullName');
      debugPrint('📧 Email: $email');
      debugPrint('📱 Phone: $phone');
      debugPrint('🖼️ Avatar: $avatarUrl');
      debugPrint('========================================');

      if (token != null && token.isNotEmpty) {
        _token = token;
      }

      if (userId != null && userId > 0) {
        userModel = UserModel(
          id: userId,
          firstName: '',
          lastName: '',
          fullName: fullName ?? '',
          email: email ?? '',
          phone: phone ?? '',
          dateOfBirth: '',
          educationLevel: '',
          avatarUrl: avatarUrl,
          token: token,
        );
        debugPrint('✅ User loaded from storage: id=$userId, name=$fullName');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ Failed to load user from storage: $e');
    }
  }

  // ✅ حفظ بيانات المستخدم في SharedPreferences
  Future<void> saveUserToStorage({
    required int id,
    required String fullName,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    await PrefHelper.saveUserData(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      avatarUrl: avatarUrl,
    );

    userModel = UserModel(
      id: id,
      firstName: '',
      lastName: '',
      fullName: fullName,
      email: email,
      phone: phone,
      dateOfBirth: '',
      educationLevel: '',
      avatarUrl: avatarUrl,
      token: _token,
    );

    debugPrint('✅ User saved to storage: id=$id, name=$fullName');
    notifyListeners();
  }

  // ✅ دالة تسجيل الخروج
  Future<bool> logout() async {
    try {
      final apiServices = ApiServices();
      await apiServices.post('logout', {});

      _token = null;
      userModel = null;

      await PrefHelper.removeToken();
      await PrefHelper.clearUserData();
      await PrefHelper.clearGuestMode();

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Logout error: $e');

      _token = null;
      userModel = null;

      await PrefHelper.removeToken();
      await PrefHelper.clearUserData();
      await PrefHelper.clearGuestMode();

      notifyListeners();
      return false;
    }
  }
}
