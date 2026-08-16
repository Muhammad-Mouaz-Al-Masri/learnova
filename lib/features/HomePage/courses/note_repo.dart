import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/note_model.dart';
import 'package:learnova/core/network/api_services.dart';

class NoteRepo {
  final ApiServices apiServices = ApiServices();

  Future<List<NoteModel>> getPublicNotes(int lessonId) async {
    try {
      final result = await apiServices.get(
        'student/lessons/$lessonId/notes/public',
      );
      final List<dynamic> data = result['data'] ?? [];
      return data.map((e) => NoteModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<NoteModel>> getPrivateNotes() async {
    try {
      final result = await apiServices.get('student/lessons/notes/private');
      final List<dynamic> data = result['data'] ?? [];
      return data.map((e) => NoteModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<NoteModel> addNote({
    required int lessonId,
    required String noteText,
    required int videoTimestampSeconds,
    required bool isPrivate,
  }) async {
    final response = await apiServices.post(
      'student/lessons/$lessonId/notes',
      null,
      queryParameters: {
        'note_text': noteText,
        'video_timestamp_seconds': videoTimestampSeconds,
        'is_private': isPrivate ? 1 : 0,
      },
    );
    return NoteModel.fromJson(response.data['data']);
  }

  // ✅ تعديل ملاحظة باستخدام note_id
  Future<bool> updateNote({
    required int noteId,
    required String noteText,
  }) async {
    try {
      debugPrint(
        '📝 PUT request to: student/notes/$noteId?note_text=$noteText',
      );
      await apiServices.put(
        'student/notes/$noteId',
        {},
        queryParameters: {'note_text': noteText},
      );
      debugPrint('✅ Note updated successfully');
      return true;
    } catch (e) {
      debugPrint('❌ Error updating note: $e');
      return false;
    }
  }

  // ✅ حذف ملاحظة باستخدام note_id
  Future<bool> deleteNote({required int noteId}) async {
    try {
      debugPrint('🗑️ DELETE request to: student/notes/$noteId');
      await apiServices.delet('student/notes/$noteId', {});
      debugPrint('✅ Note deleted successfully');
      return true;
    } catch (e) {
      debugPrint('❌ Error deleting note: $e');
      return false;
    }
  }

  // ✅ نسخ ملاحظة إلى الملاحظات الخاصة
  // ✅ نسخ ملاحظة إلى الملاحظات الخاصة
  Future<NoteModel> copyToPrivateNotes({
    required int lessonId,
    required String noteText,
    required int videoTimestampSeconds,
  }) async {
    try {
      debugPrint('📝 Copying note to private - lessonId: $lessonId');
      final response = await apiServices.post(
        'student/lessons/$lessonId/notes',
        null,
        queryParameters: {
          'note_text': noteText,
          'video_timestamp_seconds': videoTimestampSeconds,
          'is_private': 1,
        },
      );
      debugPrint('✅ Note copied to private successfully');
      debugPrint('🔍 Response: ${response.data}');
      return NoteModel.fromJson(response.data['data']);
    } catch (e) {
      debugPrint('❌ Error copying note to private: $e');
      rethrow;
    }
  }
}
