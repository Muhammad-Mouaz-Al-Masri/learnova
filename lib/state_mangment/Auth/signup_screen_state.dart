import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:learnova/Models/Auth/auth_responde.dart';
import 'package:learnova/Models/Auth/user.dart';
import 'package:learnova/features/auth/auth_repo.dart';

class SignUpScreenState extends ChangeNotifier {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController educationController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final CropController cropController = CropController();

  Uint8List? pickedImageBytes;
  Uint8List? croppedImageBytes;

  bool isLoading = false;
  bool obscurePassword = true;
  int passwordStrength = 0;
  bool goToOtp = false;
  UserModel? userModel;
  String? errorMessage; // ✅ لعرض الأخطاء

  String? selectedEducation;

  final List<String> educationLevels = [
    'Secondary',
    'High School',
    'College',
    'Bachelor',
    'Master',
    'PhD',
  ];

  // مؤشر قوة كلمة المرور (نفس السابق)
  String get passwordStrengthText {
    switch (passwordStrength) {
      case 0:
        return '';
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return '';
    }
  }

  Color get passwordStrengthColor {
    switch (passwordStrength) {
      case 0:
        return Colors.grey;
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow;
      case 4:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // اختيار الصورة (بدون تغيير)
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (image != null) {
      pickedImageBytes = await image.readAsBytes();
      croppedImageBytes = null;
      notifyListeners();
    }
  }

  void startCropping() => cropController.crop();

  void setCroppedImage(Uint8List bytes) {
    croppedImageBytes = bytes;
    pickedImageBytes = null;
    notifyListeners();
  }

  void cancelCropping() {
    pickedImageBytes = null;
    croppedImageBytes = null;
    notifyListeners();
  }

  // ✅ تم إصلاح التاريخ – نستدعي notifyListeners بعد تغيير النص
  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: Color(0xFF6C28E7)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      dobController.text =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      notifyListeners(); // ✅ يحدِّث الواجهة
    }
  }

  void onPasswordChanged(String value) {
    if (value.isEmpty) {
      passwordStrength = 0;
    } else if (value.length < 6) {
      passwordStrength = 1;
    } else if (value.length < 10) {
      passwordStrength = 2;
    } else if (RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).+$').hasMatch(value)) {
      passwordStrength = 4;
    } else {
      passwordStrength = 3;
    }
    notifyListeners();
  }

  void toggleObscurePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  // ✅ دالة التحقق من الحقول الأساسية قبل الإرسال
  String? validateFields() {
    if (firstNameController.text.trim().isEmpty) {
      return 'First name is required';
    }
    if (lastNameController.text.trim().isEmpty) return 'Last name is required';
    if (dobController.text.isEmpty) return 'Date of birth is required';
    if (emailController.text.trim().isEmpty) return 'Email is required';
    if (phoneController.text.trim().isEmpty) return 'Phone is required';
    if (passwordController.text.isEmpty) return 'Password is required';
    if (confirmPasswordController.text.isEmpty) {
      return 'Confirm password is required';
    }
    if (passwordController.text != confirmPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // ✅ الآن نعرض رسالة الخطأ عند الفشل
  Future<void> signUp() async {
    final validationError = validateFields();
    if (validationError != null) {
      errorMessage = validationError;
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = null; // مسح أي خطأ سابق
    notifyListeners();
    try {
      AuthRepo authRepo = AuthRepo();
      AuthRespond? authRespond = await authRepo.postAuth(
        first_name: firstNameController.text,
        last_name: lastNameController.text,
        phone: phoneController.text,
        date_of_birth: dobController.text,
        education_level: selectedEducation ?? 'Not Specified',
        email: emailController.text,
        password: passwordController.text,
        password_confirmation: confirmPasswordController.text,
        imageBytes: croppedImageBytes,
      );

      if (authRespond != null) {
        userModel = authRespond.user;
        goToOtp = true;
        notifyListeners();
      } else {
        errorMessage = 'Registration failed. Please try again.';
      }
    } catch (e) {
      debugPrint('SignUp error: $e');
      errorMessage = 'An error occurred. Please check your connection.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    dobController.dispose();
    educationController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
