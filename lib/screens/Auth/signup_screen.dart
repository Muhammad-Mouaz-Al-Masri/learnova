import 'package:flutter/material.dart';
import 'package:learnova/screens/Auth/log_in_screen.dart';
import 'package:learnova/screens/Auth/otp_screen.dart';
import 'package:learnova/screens/Home/home_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/Auth/login_provider.dart';
import 'package:learnova/state_mangment/Auth/signup_screen_state.dart';
import 'package:learnova/state_mangment/home_page/home_screen_state.dart';
import 'package:learnova/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});
  WebSocketChannel channel = WebSocketChannel.connect(
    Uri.parse('wss://echo.websocket.events'),
  );
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChangeNotifierProvider(
                    create: (_) => HomeScreenState(), // إنشاء الـ Controller
                    child: const HomeScreen(), // تمرير الشاشة كـ Child
                  ),
                ),
              );
            },
            child: Text('continue as guest'),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Consumer<SignUpScreenState>(
          builder: (context, state, child) {
            if (state.pickedImageBytes != null &&
                state.croppedImageBytes == null) {
              return _buildCropUI(context, state);
            }
            return _buildMainFormUI(context, state);
          },
        ),
      ),
    );
  }

  Widget _buildMainFormUI(BuildContext context, SignUpScreenState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StreamBuilder(
            stream: channel.stream,
            builder: (context, snapshot) {
              print(snapshot.data);
              print(snapshot.data);
              print(snapshot.data);
              print(snapshot.data);
              print(snapshot.data);
              print(snapshot.data);
              print(snapshot.data);
              print(snapshot.data);

              return Text(
                snapshot.hasData ? snapshot.data.toString() : 'NO DATA ',
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Learnova',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Begin your journey with your expert mentor.',
            textAlign: TextAlign.center,
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),

          Center(
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                GestureDetector(
                  onTap: () => state.pickImage(context),
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE8DFFE),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: state.croppedImageBytes != null
                          ? Image.memory(
                              state.croppedImageBytes!,
                              fit: BoxFit.cover,
                            )
                          : const Icon(
                              Icons.person,
                              size: 55,
                              color: AppTheme.primaryColor,
                            ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: GestureDetector(
                    onTap: () => state.pickImage(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Profile Picture (Optional)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'First Name',
                  hint: 'Alex',
                  controller: state.firstNameController,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputField(
                  label: 'Last Name',
                  hint: 'Morgan',
                  controller: state.lastNameController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildInputField(
            label: 'Date of Birth',
            hint: 'MM/DD/YYYY',
            icon: Icons.calendar_month_outlined,
            controller: state.dobController,
          ),
          const SizedBox(height: 16),

          _buildInputField(
            label: 'Education Level',
            hint: 'Select Level',
            icon: Icons.school_outlined,
            controller: state.educationController,
          ),
          const SizedBox(height: 16),

          _buildInputField(
            label: 'Email Address',
            hint: 'alex@example.com',
            icon: Icons.email_outlined,
            controller: state.emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),

          _buildInputField(
            label: 'Phone Number',
            hint: '+1 (555) 000-0000',
            icon: Icons.phone_outlined,
            controller: state.phoneController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),

          _buildInputField(
            label: 'Password',
            hint: '••••••••',
            icon: state.obscurePassword
                ? Icons.lock_outline
                : Icons.lock_open_outlined,
            controller: state.passwordController,
            isPassword: true,
            obscureText: state.obscurePassword,
            onIconPressed: state.toggleObscurePassword,
            onChanged: state.onPasswordChanged,
          ),
          const SizedBox(height: 8),

          _buildPasswordStrengthIndicator(state.passwordStrength),
          const SizedBox(height: 16),

          _buildInputField(
            label: 'Confirm Password',
            hint: '••••••••',
            icon: Icons.verified_user_outlined,
            controller: state.confirmPasswordController,
            isPassword: true,
            obscureText: state.obscurePassword,
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: () async {
              final state = context.read<SignUpScreenState>();

              await state.signUp();

              if (context.read<SignUpScreenState>().userModel != null &&
                  context.mounted &&
                  state.goToOtp) {
                var readAuth = context.read<AuthProvider>();
                print(readAuth.userModel.fullName);
                print(readAuth.userModel.fullName);
                print(readAuth.userModel.fullName);
                print(readAuth.userModel.fullName);

                readAuth.setUser(context.read<SignUpScreenState>().userModel!);
                state.goToOtp = false;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OtpScreen(login: false)),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: state.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Sign Up',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey.shade300)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'OR',
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey.shade300)),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account? ',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChangeNotifierProvider(
                        create: (context) => LoginProvider(),
                        child: const LogInScreen(),
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Log In',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildCropUI(BuildContext context, SignUpScreenState state) {
    return Column(
      children: [
        Expanded(
          child: Crop(
            image: state.pickedImageBytes!,
            controller: state.cropController,
            // هـنـا تـم الإسـلاح: فحص نوع النتيجة المرجعة بنظام الحزمة الجديد
            onCropped: (result) {
              if (result is CropSuccess) {
                state.setCroppedImage(result.croppedImage);
              } else if (result is CropFailure) {
                debugPrint("فشلت عملية معالجة قص الصورة: ${result.cause}");
              }
            },
            aspectRatio: 1 / 1,
            withCircleUi: true,
            baseColor: Colors.white,
            maskColor: Colors.black.withOpacity(0.6),
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => state.cancelCropping(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
              ElevatedButton(
                onPressed: () => state.startCropping(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Crop & Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    IconData? icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onIconPressed,
    Function(String)? onChanged,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF3C3446),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          onChanged: onChanged,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFCCAFFE)),
            filled: true,
            fillColor: const Color(0xFFFBF8FF),
            suffixIcon: icon != null
                ? GestureDetector(
                    onTap: onIconPressed,
                    child: Icon(icon, color: const Color(0xFFCCAFFE), size: 22),
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator(int strength) {
    return Row(
      children: List.generate(4, (index) {
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: index < 3 ? 6.0 : 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: index < strength
                  ? AppTheme.primaryColor.withOpacity(0.4 + (strength * 0.15))
                  : const Color(0xFFEFEAFA),
            ),
          ),
        );
      }),
    );
  }
}
