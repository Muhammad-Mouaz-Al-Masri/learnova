import 'package:flutter/material.dart';

class CourseCard extends StatelessWidget {
  final String imageUrl;
  final double rating;
  final String title;
  final String instructor;
  final double price;
  final int studentCount;
  final bool isSaved;
  final VoidCallback? onBookmarkTap; // حدث عند الضغط على زر الحفظ

  const CourseCard({
    super.key,
    required this.imageUrl,
    required this.rating,
    required this.title,
    required this.instructor,
    required this.price,
    required this.studentCount,
    required this.isSaved,
    this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    // تنسيق عدد الطلاب ليظهر بشكل مختصر مثل 12.5k إذا تجاوز الألف
    String formattedStudents = studentCount >= 1000
        ? '${(studentCount / 1000).toStringAsFixed(1)}k'
        : '$studentCount';

    return Container(
      width: 320, // يمكنك التحكم بالثبات أو تركها مرنة داخل Grid/ListView
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // الجزء العلوي: الصورة والتقييم باستخدام Stack
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: Image.network(
                  imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  // التعامل مع أخطاء التحميل بصورة مؤقتة
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 160,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, size: 50),
                  ),
                ),
              ),
              // بطاقة التقييم (Rating) في أعلى اليمين
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.deepPurple,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // الجزء السفلي: تفاصيل الكورس
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // عنوان الكورس
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // اسم المدرس وعدد الطلاب
                Row(
                  // mainAxisAlignment: MainAxisAlignment.between,
                  children: [
                    Text(
                      instructor,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    Text(
                      '$formattedStudents students',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // خط فاصل خفيف مثل التصميم
                Divider(color: Colors.grey[200], height: 1),
                const SizedBox(height: 12),

                // السعر وزر الحفظ (Bookmark)
                Row(
                  //  mainAxisAlignment: MainAxisAlignment.between,
                  children: [
                    Text(
                      '\$$price',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    GestureDetector(
                      onTap: onBookmarkTap,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFF3E8FF,
                          ), // خلفية بنفسجية فاتحة للزر
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: Colors.deepPurple,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
