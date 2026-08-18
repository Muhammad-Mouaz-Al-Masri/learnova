import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:learnova/features/HomePage/profile/profile_repo.dart';
import 'package:learnova/widgets/loading_widget.dart'; // ✅ استيراد withMinimumLoading

class ProfileProvider extends ChangeNotifier {
  final ProfileRepo _repo = ProfileRepo();
  final int userId;

  String userName = '';
  String userLevel = 'Learner';
  String avatarUrl = '';
  String phoneNumber = '';
  String educationLevel = '';
  String email = '';
  String fullName = '';
  String dateOfBirth = '';
  double balance = 0.0;
  bool isLoading = true;
  String? errorMessage;

  bool isDarkMode = false;

  final CropController cropController = CropController();
  Uint8List? pickedImageBytes;
  Uint8List? croppedImageBytes;
  bool isUploadingImage = false;

  ProfileProvider({required this.userId}) {
    loadProfile();
  }

  // ✅ استخدام withMinimumLoading لضمان ظهور التحميل لمدة ثانيتين
  Future<void> loadProfile() async {
    isLoading = true;
    notifyListeners();

    try {
      await withMinimumLoading(() async {
        final data = await _repo.getProfile(userId);
        userName = data['first_name'] ?? '';
        fullName = data['full_name'] ?? '';
        email = data['email'] ?? '';
        phoneNumber = data['phone'] ?? '';
        educationLevel = data['education_level'] ?? '';
        dateOfBirth = data['date_of_birth'] ?? '';
        avatarUrl = data['avatar_url'] ?? '';
        balance = await _repo.getWalletBalance();
      }());

      isLoading = false;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
    }
  }

  void toggleDarkMode(bool value) {
    isDarkMode = value;
    notifyListeners();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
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
    _uploadCroppedImage(bytes);
  }

  void cancelCropping() {
    pickedImageBytes = null;
    croppedImageBytes = null;
    notifyListeners();
  }

  Future<void> _uploadCroppedImage(Uint8List bytes) async {
    isUploadingImage = true;
    errorMessage = null;
    notifyListeners();

    try {
      debugPrint('🖼️ Cropped image size: ${bytes.length} bytes');

      if (bytes.length >= 8) {
        debugPrint('🖼️ Header: ${bytes.take(8).toList()}');
      }

      final tempDir = Directory.systemTemp;

      final file = File('${tempDir.path}/avatar_$userId.jpg');
      await file.writeAsBytes(bytes, flush: true);

      debugPrint('📁 File path: ${file.path}');
      debugPrint('📁 File exists: ${await file.exists()}');
      debugPrint('📁 File size: ${await file.length()}');

      final updatedData = await _repo.updateProfile(
        userId: userId,
        avatarFile: file,
      );

      final newUrl = updatedData['avatar_url'] ?? avatarUrl;

      debugPrint('🌐 Server avatar URL: $newUrl');

      avatarUrl = newUrl;

      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to upload image: ${e.toString()}';
      debugPrint('❌ Upload error: $e');
      notifyListeners();
    } finally {
      isUploadingImage = false;
      notifyListeners();
    }
  }

  Future<void> updatePhone(String newPhone) async {
    if (newPhone.trim().isEmpty) return;
    try {
      final updated = await _repo.updateProfile(
        userId: userId,
        phone: newPhone.trim(),
      );
      phoneNumber = updated['phone'] ?? phoneNumber;
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating phone: $e');
    }
  }

  Future<void> updateEducation(String newLevel) async {
    if (newLevel.trim().isEmpty) return;
    try {
      final updated = await _repo.updateProfile(
        userId: userId,
        educationLevel: newLevel.trim(),
      );
      educationLevel = updated['education_level'] ?? educationLevel;
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating education: $e');
    }
  }

  Future<int?> createSupportConversation() async {
    try {
      final data = await _repo.createSupportConversation();

      final conversationId = data['id'];

      if (conversationId == null) {
        throw Exception('Conversation ID not returned');
      }

      return int.parse(conversationId.toString());
    } catch (e) {
      debugPrint('❌ Failed to create support conversation: $e');
      return null;
    }
  }
}
