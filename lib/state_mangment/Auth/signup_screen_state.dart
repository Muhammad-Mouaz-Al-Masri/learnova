import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:learnova/Models/Auth/auth_responde.dart';
import 'package:learnova/Models/Auth/user.dart';
import 'dart:typed_data';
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

  bool _isPickingImage = false;
  Future<void> pickImage(BuildContext context) async {
    if (_isPickingImage) return; // إذا كانت النافذة مفتوحة بالفعل، تجاهل الضغطة
    _isPickingImage = true;

    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        pickedImageBytes = bytes;
        croppedImageBytes = null;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("خطأ أثناء اختيار الصورة: $e");
    } finally {
      _isPickingImage = false; // تحرير الحارس بعد الانتهاء
    }
  }

  void startCropping() {
    cropController.crop();
  }

  void setCroppedImage(Uint8List bytes) {
    croppedImageBytes = bytes;
    notifyListeners();
  }

  void cancelCropping() {
    pickedImageBytes = null;
    croppedImageBytes = null;
    notifyListeners();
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

  Future<void> signUp() async {
    isLoading = true;
    notifyListeners();
    try {
      AuthRepo authRepo = AuthRepo();
      AuthRespond? authRespond = await authRepo.postAuth(
        first_name: firstNameController.text,
        last_name: lastNameController.text,
        phone: phoneController.text,
        date_of_birth: dobController.text,
        education_level: educationController.text,
        email: emailController.text,
        password: passwordController.text,
        password_confirmation: confirmPasswordController.text,
      );
      print(authRespond!.status);
      print(authRespond.status);
      print(authRespond.status);
      print(authRespond.status);
      print(authRespond.status);

      print("I Am Back ");
      userModel = authRespond.user;
      print(userModel!.fullName);
      print(userModel!.email);
      print(userModel!.phone);
      print(userModel!.fullName);
      print(userModel!.fullName);

      ///////
      userModel = authRespond.user;
      goToOtp = true; // ✅ داخل الـ if فقط
        } catch (e) {
      var errorMessage = 'حدث خطأ: $e';
      print(e);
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
