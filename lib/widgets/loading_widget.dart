// lib/widgets/loading_widget.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LoadingWidget extends StatelessWidget {
  final double size;
  final String? animation; // إذا لم يتم تحديده، يختار عشوائيًا

  const LoadingWidget({super.key, this.size = 150, this.animation});

  static const List<String> _animations = [
    'Knowledge.json',
    'learning.json',
    'Online Learning Blue.json',
  ];

  String get _selectedAnimation {
    if (animation != null && _animations.contains(animation)) {
      return animation!;
    }
    // اختيار عشوائي بناءً على الوقت
    final index = DateTime.now().millisecondsSinceEpoch % _animations.length;
    return _animations[index];
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/$_selectedAnimation',
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          const Text(
            'Loading...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

/// دالة مساعدة لضمان ظهور التحميل لمدة لا تقل عن [minimum]
/// مهما كانت سرعة تحميل البيانات
Future<T> withMinimumLoading<T>(
  Future<T> future, {
  Duration minimum = const Duration(seconds: 2),
}) async {
  final stopwatch = Stopwatch()..start();
  final result = await future;
  final elapsed = stopwatch.elapsed;
  if (elapsed < minimum) {
    await Future.delayed(minimum - elapsed);
  }
  return result;
}
