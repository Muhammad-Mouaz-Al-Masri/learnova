import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:learnova/features/HomePage/courses/purchase_repo.dart';

class PurchaseProvider extends ChangeNotifier {
  final int courseId;
  final ApiServices _api = ApiServices();
  final PurchaseRepo _purchaseRepo = PurchaseRepo();

  Course? course;
  bool isLoading = true;
  String? error;
  bool isEnrolling = false;
  String? enrollError;
  bool enrollmentSuccess = false;
  double walletBalance = 0.0;
  bool isFetchingBalance = false;
  final TextEditingController priceController = TextEditingController();
  bool isPriceValid = false;
  String? priceError;

  String get courseTitle => course?.title ?? '';
  String get category => course?.categoryNames.first ?? '';
  String get instructorName => course?.teacher.fullName ?? '';
  String get instructorAvatar => course?.teacher.avatarUrl ?? '';
  String get courseImage =>
      course?.coverImage ?? course?.teacher.avatarUrl ?? '';
  double get rating => 4.8;
  int get reviewsCount => 2450;
  double get originalPrice => double.tryParse(course?.price ?? '0') ?? 0;

  bool get hasDiscount => course?.pricing.hasActiveDiscount ?? false;

  double get discountPercentage => course?.pricing.discountPercentage ?? 0;

  double get finalPrice => course?.pricing.finalPrice ?? originalPrice;

  double get totalPrice => finalPrice;

  bool get canAfford => walletBalance >= finalPrice;

  bool get balanceFetched => !isFetchingBalance && !isLoading;

  PurchaseProvider({required this.courseId}) {
    fetchCourseDetails();
    fetchWalletBalance();
  }

  Future<void> fetchCourseDetails() async {
    isLoading = true;
    notifyListeners();
    try {
      final result = await _api.get('student/courses/$courseId');
      course = Course.fromJson(result['data']);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWalletBalance() async {
    isFetchingBalance = true;
    notifyListeners();
    try {
      final result = await _api.get('student/wallet/balance');
      final dynamic balanceValue = result['data']['balance'];
      walletBalance = double.tryParse(balanceValue.toString()) ?? 0.0;
    } catch (e) {
      debugPrint('Wallet balance error: $e');
    } finally {
      isFetchingBalance = false;
      notifyListeners();
    }
  }

  void validateEnteredPrice(String enteredText) {
    if (!canAfford) return;

    final enteredPrice = double.tryParse(enteredText);

    if (enteredPrice == null) {
      priceError = 'Please enter a valid number';
      isPriceValid = false;
    } else if (enteredPrice != finalPrice) {
      priceError = 'The entered price does not match the course price';
      isPriceValid = false;
    } else {
      priceError = null;
      isPriceValid = true;
    }

    notifyListeners();
  }

  Future<void> enroll() async {
    if (!canAfford) {
      enrollError = 'Insufficient wallet balance. Please top up.';
      notifyListeners();
      return;
    }
    if (!isPriceValid) {
      enrollError = 'Please enter the correct course price first';
      notifyListeners();
      return;
    }

    isEnrolling = true;
    enrollError = null;
    notifyListeners();

    try {
      await _purchaseRepo.enrollInCourse(courseId);
      enrollmentSuccess = true;
    } catch (e) {
      if (e.toString().contains('already enrolled')) {
        enrollmentSuccess = true;
        enrollError = 'You are already enrolled in this course.';
      } else {
        enrollError = 'Enrollment failed. Please try again.';
      }
    } finally {
      isEnrolling = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    priceController.dispose();
    super.dispose();
  }
}
