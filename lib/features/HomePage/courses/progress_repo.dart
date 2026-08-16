import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:learnova/core/network/api_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressRepo {
  final ApiServices _api = ApiServices();
  static const String _pendingProgressKey = 'pending_progress';

  // جلب آخر تقدم للدرس
  Future<Map<String, dynamic>?> getProgress(int lessonId) async {
    try {
      final result = await _api.get('student/lesson/$lessonId/progress');
      return result['data'];
    } catch (e) {
      return null;
    }
  }

  // تحديث التقدم (عدد الثواني) واختيارياً إنهاء الدرس
  Future<void> updateProgress(
    int lessonId,
    int watchedSeconds, {
    bool isFinished = false,
  }) async {
    debugPrint('========================================');
    debugPrint('📤 updateProgress called');
    debugPrint('📝 Lesson ID: $lessonId');
    debugPrint('⏱️ Watched seconds: $watchedSeconds');
    debugPrint('✅ Is finished: $isFinished');
    debugPrint('========================================');

    try {
      String query =
          'student/lesson/$lessonId/progress?watched_seconds=$watchedSeconds';
      if (isFinished) {
        query += '&is_finished=1';
      }
      debugPrint('🌐 Sending to server: $query');
      await _api.post(query, null);
      debugPrint('✅ Progress sent to server');
    } catch (e) {
      debugPrint('❌ Failed to send, saving locally: $e');
      await _savePendingProgress(lessonId, watchedSeconds, isFinished);
      debugPrint('💾 Progress saved locally');
    }
  }

  // وضع علامة "مكتمل" مباشرة
  Future<void> markCompleted(int lessonId) async {
    debugPrint('========================================');
    debugPrint('✅ markCompleted called for lesson: $lessonId');
    debugPrint('========================================');

    try {
      await _api.post('student/lesson/$lessonId/complete', null);
      debugPrint('✅ Lesson $lessonId marked as completed on server');
    } catch (e) {
      debugPrint('❌ Failed to mark completed, saving locally: $e');
      await _savePendingProgress(lessonId, 0, true);
      debugPrint('💾 Completion saved locally');
    }
  }

  // ✅ حفظ التقدم المحلي - لا يستبدل is_finished=true بـ false
  Future<void> _savePendingProgress(
    int lessonId,
    int watchedSeconds,
    bool isFinished,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final String? existing = prefs.getString(_pendingProgressKey);
    List<Map<String, dynamic>> pending = [];

    if (existing != null) {
      pending = List<Map<String, dynamic>>.from(
        json.decode(existing).map((e) => Map<String, dynamic>.from(e)),
      );
    }

    final existingIndex = pending.indexWhere((p) => p['lesson_id'] == lessonId);

    if (existingIndex != -1) {
      // ✅ إذا كان الدرس مكتملاً بالفعل، لا تستبدله بـ false
      final wasFinished = pending[existingIndex]['is_finished'] as bool;
      final oldWatchedSeconds =
          pending[existingIndex]['watched_seconds'] as int;

      pending[existingIndex] = {
        'lesson_id': lessonId,
        'watched_seconds': watchedSeconds > oldWatchedSeconds
            ? watchedSeconds
            : oldWatchedSeconds,
        'is_finished': wasFinished || isFinished, // ✅ لا تستبدل true بـ false
      };
    } else {
      pending.add({
        'lesson_id': lessonId,
        'watched_seconds': watchedSeconds,
        'is_finished': isFinished,
      });
    }

    await prefs.setString(_pendingProgressKey, json.encode(pending));

    final savedIndex = existingIndex != -1 ? existingIndex : pending.length - 1;
    debugPrint('💾 SAVED LOCALLY:');
    debugPrint('   Lesson ID: $lessonId');
    debugPrint('   Watched seconds: ${pending[savedIndex]['watched_seconds']}');
    debugPrint('   Is finished: ${pending[savedIndex]['is_finished']}');
    debugPrint('   All pending: $pending');
  }

  // ✅ مزامنة التقدم المحلي مع الخادم
  Future<void> syncPendingProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final String? existing = prefs.getString(_pendingProgressKey);

    if (existing == null || existing.isEmpty) {
      debugPrint('📭 No pending progress to sync');
      return;
    }

    final List<dynamic> pendingList = json.decode(existing);
    debugPrint('🔄 Syncing ${pendingList.length} pending progress items...');

    for (var item in pendingList) {
      final lessonId = item['lesson_id'] as int;
      final watchedSeconds = item['watched_seconds'] as int;
      final isFinished = item['is_finished'] as bool;

      debugPrint(
        '📤 Syncing lesson $lessonId - $watchedSeconds seconds - finished: $isFinished',
      );

      try {
        if (isFinished) {
          // ✅ إرسال progress مع is_finished=1 ثم markCompleted
          await updateProgress(lessonId, watchedSeconds, isFinished: true);
          await markCompleted(lessonId);
        } else {
          await updateProgress(lessonId, watchedSeconds);
        }
        debugPrint('✅ Synced lesson $lessonId');
      } catch (e) {
        debugPrint('❌ Failed to sync lesson $lessonId: $e');
        return;
      }
    }

    await prefs.remove(_pendingProgressKey);
    debugPrint('✅ All pending progress synced and cleared');
  }
}
