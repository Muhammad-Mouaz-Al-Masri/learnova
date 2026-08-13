import 'package:flutter/material.dart';
import 'package:learnova/Models/Auth/auth_responde.dart';
import 'package:learnova/Models/Auth/user.dart';
import 'package:learnova/features/auth/auth_repo.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:provider/provider.dart';

class OtpScreenState extends ChangeNotifier {
  final int codeLength = 6;
  final List<String> _otpCode = List.filled(6, "");
  int _focusedIndex = 0;

  List<String> get otpCode => _otpCode;
  int get focusedIndex => _focusedIndex;

  // ✅ إضافة الخاصية المطلوبة
  bool get isCodeComplete => _otpCode.every((digit) => digit.isNotEmpty);

  void onKeyTap(String value) {
    if (_focusedIndex < codeLength) {
      _otpCode[_focusedIndex] = value;
      if (_focusedIndex < codeLength - 1) {
        _focusedIndex++;
      }
      notifyListeners(); // ✅ يحدّث الزر
    }
  }

  void onDeleteTap() {
    if (_otpCode[_focusedIndex].isNotEmpty) {
      _otpCode[_focusedIndex] = "";
    } else if (_focusedIndex > 0) {
      _focusedIndex--;
      _otpCode[_focusedIndex] = "";
    }
    notifyListeners(); // ✅ يحدّث الزر
  }

  void setFocusedIndex(int index) {
    _focusedIndex = index;
    notifyListeners();
  }

  void resendCode() {
    print("Resending OTP Code...");
  }

  Future<void> verifyAndContinue(
    BuildContext context,
    UserModel userModel,
    String password,
    String verify,
  ) async {
    String fullCode = _otpCode.join();

    if (fullCode.length != codeLength) {
      print("Code incomplete");
      return;
    }

    try {
      AuthRepo authRepo = AuthRepo();
      AuthRespond? authRespond = await authRepo.verifyOtp(
        first_name: userModel.firstName ?? '',
        last_name: userModel.lastName ?? '',
        date_of_birth: userModel.dateOfBirth ?? '',
        education_level: userModel.educationLevel ?? '',
        password: password,
        password_confirmed: verify,
        phone: userModel.phone ?? '',
        email: userModel.email ?? '',
        otp: fullCode,
      );

      if (authRespond != null) {
        print('Token: ${authRespond.token}');
        print('User: ${authRespond.user.fullName}');
        context.read<AuthProvider>().setToken(authRespond.token!);
      }
    } catch (e) {
      print('Error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
