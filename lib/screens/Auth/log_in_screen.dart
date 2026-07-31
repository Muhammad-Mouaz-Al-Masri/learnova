import 'package:flutter/material.dart';
import 'package:learnova/screens/Auth/otp_screen.dart';
import 'package:learnova/screens/Auth/signup_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/Auth/login_provider.dart';
import 'package:learnova/state_mangment/Auth/signup_screen_state.dart';
import 'package:learnova/theme/theme.dart';
import 'package:provider/provider.dart';

class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  @override
  Widget build(BuildContext context) {
    var read = context.read<LoginProvider>();
    var watch = context.watch<LoginProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFCF9FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20.0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      constraints.maxHeight - 40, // لضمان بقاء الفوتر بالأسفل
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        'Learnova',
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),

                      // النص الفرعي
                      Text(
                        'Step into your focused learning space.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF7A7585),
                        ),
                      ),
                      const SizedBox(height: 40),

                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // حقل البريد الإلكتروني
                            Text(
                              'Email Address',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            _buildTextField(
                              hintText: 'name@example.com',
                              keyboardType: TextInputType.emailAddress,
                              controller: watch.emailController,
                            ),
                            const SizedBox(height: 20),

                            // حقل كلمة المرور مع زر "نسيت كلمة المرور"
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Password',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    // أضف أكواد الانتقال لصفحة استعادة كلمة المرور هنا
                                  },
                                  child: Text(
                                    'Forgot Password?',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppTheme.primaryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _buildTextField(
                              controller: watch.passwordController,
                              hintText: 'Enter your password',
                              obscureText: watch.obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  watch.obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: const Color(0xFF7A7585),
                                ),
                                onPressed: () {
                                  read.obscurePassword = !watch.obscurePassword;
                                },
                              ),
                            ),
                            const SizedBox(height: 30),

                            // زر تسجيل الدخول
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  await read.logIn(
                                    read.emailController.text,
                                    read.passwordController.text,
                                  );
                                  if (read.loginSuccessful) {
                                    print("I am testin Auth Provider");
                                    print("I am testin Auth Provider");
                                    print("I am testin Auth Provider");
                                    print("I am testin Auth Provider");

                                    var readAuth = context.read<AuthProvider>();

                                    readAuth.userModel = read.getUserModel();
                                    readAuth.password = read.getPassword();
                                    readAuth.confirmPassword = read
                                        .getPassword();
                                    readAuth.setInformations(
                                      read.getUserModel(),
                                      read.getPassword(),
                                    );
                                    print(readAuth.userModel.email);
                                    print(readAuth.userModel.firstName);
                                    print(readAuth.userModel.phone);

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            OtpScreen(login: true),
                                      ),
                                    );
                                  }
                                },
                                style: Theme.of(
                                  context,
                                ).elevatedButtonTheme.style,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: watch.obscurePassword == true
                                      ? const [
                                          Text(
                                            'Log In',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Icon(
                                            Icons.login,
                                          ), // أيقونة السهم الجانبية
                                        ]
                                      : [
                                          CircularProgressIndicator(),
                                          SizedBox(width: 8),
                                          Icon(Icons.login),
                                        ], // أيقونة السهم الجا],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // زر إنشاء حساب جديد
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChangeNotifierProvider(
                                    create: (_) => SignUpScreenState(),
                                    child: SignUpScreen(),
                                  ),
                                ),
                              );

                              // أكواد الانتقال لصفحة التسجيل (Sign Up)
                            },
                            child: Text(
                              'Sign Up',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),

                      // هذه المساحة لضمان دفع الفوتر للأسفل
                      const Spacer(),
                      const SizedBox(height: 24),

                      // الفوتر (الروابط وحقوق النشر)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildFooterLink('Privacy Policy'),
                          const SizedBox(width: 16),
                          _buildFooterLink('Terms of Service'),
                          const SizedBox(width: 16),
                          _buildFooterLink('Support'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '© 2024 Learnova Inc. All rights reserved.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFAAA5B1),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // دالة مساعدة لبناء حقول النصوص بشكل متكرر ونظيف (Reusable Widget)
  Widget _buildTextField({
    required String hintText,
    required TextEditingController controller,

    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFFAAA5B1), fontSize: 14),
        filled: true,
        // لون خلفية الحقل كما في التصميم (بنفسجي فاتح جداً)
        fillColor: AppTheme.primaryColor.withOpacity(0.04),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1),
        ),
      ),
    );
  }

  // دالة مساعدة لبناء روابط الفوتر
  Widget _buildFooterLink(String text) {
    return GestureDetector(
      onTap: () {},
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF7A7585),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
