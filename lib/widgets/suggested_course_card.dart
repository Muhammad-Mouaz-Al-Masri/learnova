import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';

class SuggestedCourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;
  final double rating;
  final int reviewCount;

  const SuggestedCourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final primaryColor = theme.primaryColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;

    // ==========================================================
    // تحديد حالة السعر
    // ==========================================================

    // إذا كان مسجلاً → لا يوجد سعر إطلاقاً
    final bool isEnrolled = course.isEnrolled;

    // الخصم يظهر فقط إذا:
    // 1. المستخدم غير مسجل
    // 2. يوجد خصم فعال
    // 3. السعر القديم أكبر من السعر الجديد
    final bool hasDiscount =
        !isEnrolled &&
        course.pricing.hasActiveDiscount &&
        course.pricing.originalPrice > course.pricing.finalPrice;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryColor.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ==================================================
            // صورة الكورس
            // ==================================================
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Container(
                    height: 100,
                    width: double.infinity,
                    color: primaryColor.withOpacity(0.1),
                    child: course.coverImage.isNotEmpty
                        ? Image.network(
                            course.coverImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.image,
                              size: 40,
                              color: primaryColor,
                            ),
                          )
                        : Icon(Icons.image, size: 40, color: primaryColor),
                  ),
                ),

                // ==================================================
                // شارة الخصم
                // تظهر فقط لغير المسجل
                // ==================================================
                if (hasDiscount)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '-${course.pricing.discountPercentage.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // ==================================================
                // شارة Enrolled
                // ==================================================
                if (isEnrolled)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Enrolled',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ==================================================
                  // عنوان الكورس
                  // ==================================================
                  Text(
                    course.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // ==================================================
                  // التقييم
                  // ==================================================
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        rating > 0 ? rating.toStringAsFixed(1) : '0.0',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '($reviewCount)',
                        style: TextStyle(
                          fontSize: 11,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // ==================================================
                  // السعر + حالة التسجيل
                  // ==================================================
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ==================================================
                      // إذا كان مسجلاً:
                      // لا نعرض أي سعر نهائياً
                      // ==================================================
                      if (isEnrolled)
                        const SizedBox.shrink()
                      // ==================================================
                      // إذا كان هناك خصم
                      // ==================================================
                      else if (hasDiscount)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // السعر القديم
                                Text(
                                  '\$${course.pricing.originalPrice.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: secondaryTextColor,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: Colors.red,
                                    decorationThickness: 1.5,
                                  ),
                                ),

                                const SizedBox(height: 1),

                                // السعر الجديد
                                Text(
                                  '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(width: 6),

                            // نسبة الخصم
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '-${course.pricing.discountPercentage.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        )
                      // ==================================================
                      // غير مسجل + لا يوجد خصم
                      // ==================================================
                      else
                        Text(
                          '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),

                      const Spacer(),

                      // ==================================================
                      // حالة الكورس
                      // ==================================================
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isEnrolled
                              ? Colors.green.withOpacity(0.1)
                              : primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isEnrolled ? 'Enrolled' : 'Enroll',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isEnrolled ? Colors.green : primaryColor,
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
      ),
    );
  }
}
