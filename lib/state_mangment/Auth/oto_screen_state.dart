import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:learnova/Models/Auth/auth_responde.dart';
import 'package:learnova/Models/Auth/user.dart';
import 'package:learnova/core/services/realtime_service.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/features/auth/auth_repo.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:provider/provider.dart';

class OtpScreenState extends ChangeNotifier {
  final int codeLength = 6;
  final List<String> _otpCode = List.filled(6, "");
  int _focusedIndex = 0;

  List<String> get otpCode => _otpCode;
  int get focusedIndex => _focusedIndex;

  bool get isCodeComplete => _otpCode.every((digit) => digit.isNotEmpty);

  void onKeyTap(String value) {
    if (_focusedIndex < codeLength) {
      _otpCode[_focusedIndex] = value;
      if (_focusedIndex < codeLength - 1) {
        _focusedIndex++;
      }
      notifyListeners();
    }
  }

  void onDeleteTap() {
    if (_otpCode[_focusedIndex].isNotEmpty) {
      _otpCode[_focusedIndex] = "";
    } else if (_focusedIndex > 0) {
      _focusedIndex--;
      _otpCode[_focusedIndex] = "";
    }
    notifyListeners();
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
    String verify, {
    Uint8List? imageBytes,
  }) async {
    String fullCode = _otpCode.join();

    if (fullCode.length != codeLength) {
      print("Code incomplete");
      return;
    }

    try {
      AuthRepo authRepo = AuthRepo();
      AuthRespond? authRespond = await authRepo.verifyOtp(
        first_name: userModel.firstName,
        last_name: userModel.lastName,
        date_of_birth: userModel.dateOfBirth,
        education_level: userModel.educationLevel,
        password: password,
        password_confirmed: verify,
        phone: userModel.phone,
        email: userModel.email,
        otp: fullCode,
        imageBytes: imageBytes,
      );

      if (authRespond != null && authRespond.token != null) {
        final authProvider = context.read<AuthProvider>();

        // حفظ التوكن
        authProvider.setToken(authRespond.token!);
        await PrefHelper.saveToken(authRespond.token!);

        // ✅ التحقق من أن user ليس null
        final user = authRespond.user;

        if (user != null) {
          await RealtimeService.instance.init();
          await RealtimeService.instance.subscribeToUserChannel(user.id);
          await RealtimeService.instance.init();
          await RealtimeService.instance.subscribeToUserChannel(user.id);
          debugPrint('========================================');
          debugPrint('✅ OTP VERIFIED - SAVING USER DATA');
          debugPrint('========================================');
          debugPrint('🆔 ID: ${user.id}');
          debugPrint('📛 Full Name: ${user.fullName}');
          debugPrint('📧 Email: ${user.email}');
          debugPrint('📱 Phone: ${user.phone}');
          debugPrint('🖼️ Avatar: ${user.avatarUrl}');
          debugPrint('========================================');

          await authProvider.saveUserToStorage(
            id: user.id,
            fullName: user.fullName,
            email: user.email,
            phone: user.phone,
            avatarUrl: user.avatarUrl,
          );
        } else {
          debugPrint('❌ authRespond.user is null');
        }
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
