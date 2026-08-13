import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/note_model.dart';
import 'package:learnova/core/network/api_services.dart';

class NoteRepo {
  final ApiServices apiServices = ApiServices();

  // ✅ جلب الملاحظات العامة لدرس معين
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

  // ✅ جلب جميع الملاحظات الخاصة
  Future<List<NoteModel>> getPrivateNotes() async {
    try {
      final result = await apiServices.get('student/lessons/notes/private');
      final List<dynamic> data = result['data'] ?? [];
      return data.map((e) => NoteModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // ✅ إضافة ملاحظة جديدة (عامة أو خاصة)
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
    // ✅ التعامل مع الاستجابة التي قد تحتوي على student كائن
    return NoteModel.fromJson(response.data['data']);
  }

  // ✅ تعديل ملاحظة
  Future<bool> updateNote({
    required int noteId,
    required String noteText,
  }) async {
    try {
      await apiServices.put('student/notes/$noteId', {'note_text': noteText});
      return true;
    } catch (e) {
      debugPrint('Error updating note: $e');
      return false;
    }
  }

  // ✅ حذف ملاحظة
  Future<bool> deleteNote({required int noteId}) async {
    try {
      await apiServices.delet('student/notes/$noteId', {});
      return true;
    } catch (e) {
      debugPrint('Error deleting note: $e');
      return false;
    }
  }

  // ✅ تحويل ملاحظة عامة إلى خاصة
  Future<bool> makeNotePrivate({required int noteId}) async {
    try {
      await apiServices.put('student/notes/$noteId', {'is_private': 1});
      return true;
    } catch (e) {
      debugPrint('Error making note private: $e');
      return false;
    }
  }

  // ✅ نسخ ملاحظة إلى الملاحظات الخاصة
  Future<NoteModel> copyToPrivateNotes({
    required int lessonId,
    required String noteText,
    required int videoTimestampSeconds,
  }) async {
    final response = await apiServices.post(
      'student/lessons/$lessonId/notes',
      null,
      queryParameters: {
        'note_text': noteText,
        'video_timestamp_seconds': videoTimestampSeconds,
        'is_private': 1,
      },
    );
    return NoteModel.fromJson(response.data['data']);
  }
}
