class Category {
  final int id;
  final String name;
  final String created_at;
  final String updated_at;

  Category({
    required this.id,
    required this.name,
    required this.created_at,
    required this.updated_at,
  });

  // التصحيح: استقبال Map وليس List
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'error',
      created_at: json['created_at'] ?? 'error',
      updated_at: json['updated_at'] ?? 'error',
    );
  }
}

class CategoryResponse {
  final int status;
  final String message;
  final List<Category> data;

  CategoryResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    // تحويل القائمة الموجودة داخل data إلى قائمة من كائنات Category
    var list = json['data'] as List;
    List<Category> dataList = list.map((e) => Category.fromJson(e)).toList();

    return CategoryResponse(
      status: json['status'],
      message: json['message'],
      data: dataList,
    );
  }
}
