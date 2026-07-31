import 'package:dio/dio.dart';
import 'package:learnova/Models/Home_page/categorie.dart';
import 'package:learnova/core/network/api_services.dart';

class CategoriesRepo {
  final ApiServices apiServices = ApiServices();

  Future<CategoryResponse> getAllCategories() async {
    try {
      final result = await apiServices.get('student/categories');

      // تحويل النتيجة إلى Map<String, dynamic> بغض النظر عن شكلها الأصلي
      Map<String, dynamic> jsonMap;

      if (result is Response) {
        // إذا كانت النتيجة كائن Response من Dio
        jsonMap = result.data as Map<String, dynamic>;
      } else if (result is Map<String, dynamic>) {
        // إذا كانت النتيجة مباشرة Map (هذا هو الحال الأغلب)
        jsonMap = result;
      } else {
        // أي نوع آخر غير متوقع
        throw Exception('Unexpected response type: ${result.runtimeType}');
      }

      // تحقق من وجود المفتاح "data" للتأكد من صحة الاستجابة
      if (!jsonMap.containsKey('data')) {
        throw Exception('Invalid response structure: missing "data" key');
      }

      print("✅ Success fetching categories");
      return CategoryResponse.fromJson(jsonMap);
    } catch (e) {
      print("❌ Error in CategoriesRepo: $e");
      rethrow; // يسمح للمتصل بالتقاط الاستثناء
    }
  }
}
