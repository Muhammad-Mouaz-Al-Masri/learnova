import 'package:flutter/material.dart';
import 'package:learnova/core/utils/pref_helper.dart';
import 'package:learnova/screens/Home/home_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/Auth/oto_screen_state.dart';
import 'package:learnova/state_mangment/Auth/signup_screen_state.dart';
import 'package:learnova/state_mangment/home_page/home_screen_state.dart';
import 'package:provider/provider.dart';

class OtpScreen extends StatelessWidget {
  OtpScreen({super.key, required this.login});
  bool login;
  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color(0xFF9D4EDD);
    final lightPurple = const Color(0xFFC77DFF).withOpacity(0.6);

    return ChangeNotifierProvider(
      create: (_) => OtpScreenState(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Learnova',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Consumer<OtpScreenState>(
          builder: (context, state, child) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        const Text(
                          'Enter Verification Code',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'We’ve sent a 6-digit code to your\nemail.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // حقول الـ OTP الستة
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(state.codeLength, (index) {
                            bool isFocused = state.focusedIndex == index;
                            return GestureDetector(
                              onTap: () => state.setFocusedIndex(index),
                              child: Container(
                                width: 48,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isFocused
                                        ? primaryColor
                                        : Colors.grey.shade300,
                                    width: isFocused ? 2 : 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  state.otpCode[index],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),

                        // نص إعادة إرسال الكود
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Didn’t receive the code? ",
                              style: TextStyle(color: Colors.grey),
                            ),
                            GestureDetector(
                              onTap: state.resendCode,
                              child: Text(
                                "Resend Code",
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // زر التحقق والمتابعة
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              var read = context.read<SignUpScreenState>();
                              var readAuth = context.read<AuthProvider>();

                              // استدعاء التحقق (يفترض أن يخزّن التوكن داخل AuthProvider)
                              if (login == false) {
                                print(readAuth.userModel.fullName);
                                print(readAuth.userModel.fullName);
                                print(readAuth.userModel.fullName);
                                print(readAuth.userModel.fullName);
                                await state.verifyAndContinue(
                                  context,
                                  readAuth.userModel,
                                  read.passwordController.text,
                                  read.confirmPasswordController.text,
                                );
                              } else {
                                await state.verifyAndContinue(
                                  context,
                                  readAuth.userModel,
                                  readAuth.password,
                                  readAuth.confirmPassword,
                                );
                              }

                              // الحصول على التوكن من AuthProvider وحفظه للتطبيقات المستقبلية
                              final token = readAuth
                                  .token; // تأكد من وجود getter 'token' في AuthProvider
                              if (token != null && token.isNotEmpty) {
                                await PrefHelper.saveToken(token);
                              }

                              // الانتقال للصفحة الرئيسية (مع التأكد من عدم العودة لشاشة OTP)
                              if (context.mounted) {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChangeNotifierProvider(
                                      create: (_) => HomeScreenState(),
                                      child: const HomeScreen(),
                                    ),
                                  ),
                                  (route) => false,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: lightPurple,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Verify & Continue',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // لوحة المفاتيح المخصصة في أسفل الشاشة
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(
                      0xFFF5F3FF,
                    ), // خلفية لوحة المفاتيح الفاتحة كما بالصورة
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildKeyboardRow(["1", "2", "3"], state),
                      const SizedBox(height: 20),
                      _buildKeyboardRow(["4", "5", "6"], state),
                      const SizedBox(height: 20),
                      _buildKeyboardRow(["7", "8", "9"], state),
                      const SizedBox(height: 20),
                      _buildKeyboardRow(["", "0", "backspace"], state),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ويدجت لبناء صفوف لوحة المفاتيح
  Widget _buildKeyboardRow(List<String> keys, OtpScreenState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((key) {
        return Expanded(
          child: InkWell(
            onTap: () {
              if (key.isEmpty) return;
              if (key == "backspace") {
                state.onDeleteTap();
              } else {
                state.onKeyTap(key);
              }
            },
            child: Container(
              height: 48,
              alignment: Alignment.center,
              child: key == "backspace"
                  ? const Icon(Icons.backspace_outlined, color: Colors.black)
                  : Text(
                      key,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
