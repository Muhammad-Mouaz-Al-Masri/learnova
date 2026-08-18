import 'package:flutter/material.dart';
import 'package:learnova/Models/courses/course.dart';

class TopRatedCourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;
  final double rating;
  final int reviewCount;

  const TopRatedCourseCard({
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
    final dividerColor = theme.dividerColor;

    // ==========================================================
    // حالة التسجيل
    // ==========================================================

    final bool isEnrolled = course.isEnrolled;

    // ==========================================================
    // هل يوجد خصم فعلي؟
    // ==========================================================

    final bool hasDiscount =
        !isEnrolled &&
        course.pricing.hasActiveDiscount &&
        course.pricing.originalPrice > course.pricing.finalPrice;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: theme.brightness == Brightness.dark
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================================================
            // صورة الكورس
            // ==================================================
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    color: primaryColor.withOpacity(0.1),
                    child: course.coverImage.isNotEmpty
                        ? Image.network(
                            course.coverImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.image,
                              size: 60,
                              color: primaryColor,
                            ),
                          )
                        : Icon(Icons.image, size: 60, color: primaryColor),
                  ),
                ),

                // ==================================================
                // شارة الخصم
                // ==================================================
                if (hasDiscount)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                      child: Text(
                        '-${course.pricing.discountPercentage.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                // ==================================================
                // Enrolled
                // ==================================================
                if (isEnrolled)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Enrolled',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==================================================
                  // العنوان
                  // ==================================================
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ==================================================
                  // الوصف
                  // ==================================================
                  Text(
                    course.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryTextColor,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ==================================================
                  // Divider
                  // ==================================================
                  Divider(height: 1, color: dividerColor),

                  const SizedBox(height: 12),

                  // ==================================================
                  // المدرس
                  // ==================================================
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundImage: course.teacher.avatarUrl.isNotEmpty
                            ? NetworkImage(course.teacher.avatarUrl)
                            : null,
                        child: course.teacher.avatarUrl.isEmpty
                            ? Icon(Icons.person, size: 16, color: primaryColor)
                            : null,
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          course.teacher.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ==================================================
                  // التقييم + السعر
                  // ==================================================
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ==================================================
                      // التقييم
                      // ==================================================
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber,
                            ),

                            const SizedBox(width: 4),

                            Text(
                              rating > 0 ? rating.toStringAsFixed(1) : '0.0',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),

                            const SizedBox(width: 4),

                            Text(
                              '($reviewCount)',
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // ==================================================
                      // السعر
                      //
                      // مهم جداً:
                      // إذا كان مسجلاً لا نعرض السعر نهائياً
                      // ==================================================
                      if (!isEnrolled)
                        if (hasDiscount)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // السعر القديم + نسبة الخصم
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '\$${course.pricing.originalPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondaryTextColor,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: Colors.red,
                                      decorationThickness: 1.5,
                                    ),
                                  ),

                                  const SizedBox(width: 6),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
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
                              ),

                              const SizedBox(height: 2),

                              // السعر بعد الخصم
                              Text(
                                '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          )
                        else
                          // السعر العادي
                          Text(
                            '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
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
