import 'package:flutter/material.dart';
import 'package:learnova/screens/Auth/log_in_screen.dart';
import 'package:learnova/screens/Auth/otp_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/Auth/login_provider.dart';
import 'package:learnova/state_mangment/Auth/signup_screen_state.dart';
import 'package:learnova/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:crop_your_image/crop_your_image.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: []),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Consumer<SignUpScreenState>(
          builder: (context, state, child) {
            // إذا تم اختيار صورة ولم تقص بعد، نعرض واجهة القص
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
          const SizedBox(height: 20),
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

          // صورة البروفايل
          Center(
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                GestureDetector(
                  onTap: () => state.pickImage(),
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
                    onTap: () => state.pickImage(),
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

          // الأسماء
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'First Name',
                  hint: 'Alex',
                  controller: state.firstNameController,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: 'Last Name',
                  hint: 'Morgan',
                  controller: state.lastNameController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // التاريخ
          _buildDateField(context, state),
          const SizedBox(height: 16),

          // التعليم
          _buildEducationDropdown(state),
          const SizedBox(height: 16),

          _buildTextField(
            label: 'Email Address',
            hint: 'alex@example.com',
            controller: state.emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),

          _buildTextField(
            label: 'Phone Number',
            hint: '+1 (555) 000-0000',
            controller: state.phoneController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),

          // كلمة المرور
          _buildPasswordField(state),
          const SizedBox(height: 8),

          // مؤشر القوة مع النص
          Row(
            children: [
              ...List.generate(4, (index) {
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: index < 3 ? 6.0 : 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: index < state.passwordStrength
                          ? state.passwordStrengthColor
                          : const Color(0xFFEFEAFA),
                    ),
                  ),
                );
              }),
              const SizedBox(width: 8),
              Text(
                state.passwordStrengthText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: state.passwordStrengthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildTextField(
            label: 'Confirm Password',
            hint: '••••••••',
            controller: state.confirmPasswordController,
            isPassword: true,
            obscureText: state.obscurePassword,
            icon: state.obscurePassword
                ? Icons.lock_outline
                : Icons.lock_open_outlined,
            onIconPressed: state.toggleObscurePassword,
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: () async {
              final signUpState = context.read<SignUpScreenState>();
              await signUpState.signUp();

              if (!context.mounted) return;

              // عرض أي رسالة خطأ
              if (signUpState.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(signUpState.errorMessage!)),
                );
                signUpState.errorMessage = null;
                return;
              }

              final user = signUpState.userModel;
              final shouldGoToOtp = signUpState.goToOtp;

              if (user != null && shouldGoToOtp) {
                context.read<AuthProvider>().setUser(user);
                signUpState.goToOtp = false;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OtpScreen(
                      login: false,
                      imageBytes: signUpState.croppedImageBytes,
                    ),
                  ),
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
            onCropped: (result) {
              if (result is CropSuccess) {
                state.setCroppedImage(result.croppedImage);
              } else if (result is CropFailure) {
                debugPrint("Cropping failed: ${result.cause}");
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

  // --- دوال بناء الحقول ---
  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isPassword = false,
    bool obscureText = false,
    IconData? icon,
    VoidCallback? onIconPressed,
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
          keyboardType: keyboardType,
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

  Widget _buildDateField(BuildContext context, SignUpScreenState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date of Birth',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF3C3446),
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => state.pickDate(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF8FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: const Color(0xFFCCAFFE),
                  size: 22,
                ),
                const SizedBox(width: 12),
                Text(
                  state.dobController.text.isEmpty
                      ? 'MM/DD/YYYY'
                      : state.dobController.text,
                  style: TextStyle(
                    color: state.dobController.text.isEmpty
                        ? const Color(0xFFCCAFFE)
                        : Colors.black,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEducationDropdown(SignUpScreenState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Education Level',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF3C3446),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF8FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: state.selectedEducation,
              isExpanded: true,
              hint: const Text(
                'Select Level',
                style: TextStyle(color: Color(0xFFCCAFFE)),
              ),
              icon: Icon(
                Icons.school_outlined,
                color: const Color(0xFFCCAFFE),
                size: 22,
              ),
              items: state.educationLevels.map((e) {
                return DropdownMenuItem(value: e, child: Text(e));
              }).toList(),
              onChanged: (val) {
                state.selectedEducation = val;
                state.notifyListeners();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(SignUpScreenState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Password',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF3C3446),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: state.passwordController,
          obscureText: state.obscurePassword,
          onChanged: state.onPasswordChanged,
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: const TextStyle(color: Color(0xFFCCAFFE)),
            filled: true,
            fillColor: const Color(0xFFFBF8FF),
            suffixIcon: GestureDetector(
              onTap: state.toggleObscurePassword,
              child: Icon(
                state.obscurePassword
                    ? Icons.lock_outline
                    : Icons.lock_open_outlined,
                color: const Color(0xFFCCAFFE),
                size: 22,
              ),
            ),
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
}
