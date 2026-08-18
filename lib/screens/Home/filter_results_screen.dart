import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learnova/state_mangment/home_page/filter_results_provider.dart';
import 'package:learnova/screens/course/course_details.dart';
import 'package:learnova/state_mangment/course/course_details_provider.dart';
import 'package:learnova/Models/courses/course.dart';

class FilterResultsScreen extends StatelessWidget {
  const FilterResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;

    return Consumer<FilterResultsProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Search Results',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.error != null
              ? Center(
                  child: Text(
                    'Error: ${provider.error}',
                    style: TextStyle(color: textColor),
                  ),
                )
              : Column(
                  children: [
                    // ==================================================
                    // صف التحكم
                    // ==================================================
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Sort
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: theme.dividerColor),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<SortOption>(
                                value: provider.sortOption,
                                isDense: true,
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: textColor,
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                                onChanged: (SortOption? newOption) {
                                  if (newOption != null) {
                                    provider.setSortOption(newOption);
                                  }
                                },
                                items: SortOption.values.map((
                                  SortOption option,
                                ) {
                                  return DropdownMenuItem<SortOption>(
                                    value: option,
                                    child: Text(provider.getSortLabel(option)),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),

                          // View type
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: theme.dividerColor),
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () =>
                                      provider.setViewType(ViewType.list),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: provider.viewType == ViewType.list
                                          ? primaryColor
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.view_list_rounded,
                                      size: 20,
                                      color: provider.viewType == ViewType.list
                                          ? Colors.white
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () =>
                                      provider.setViewType(ViewType.grid),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: provider.viewType == ViewType.grid
                                          ? primaryColor
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.grid_view_rounded,
                                      size: 20,
                                      color: provider.viewType == ViewType.grid
                                          ? Colors.white
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ==================================================
                    // النتائج
                    // ==================================================
                    Expanded(
                      child: provider.courses.isEmpty
                          ? Center(
                              child: Text(
                                'No courses found',
                                style: TextStyle(color: textColor),
                              ),
                            )
                          : provider.viewType == ViewType.list
                          ? ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              itemCount: provider.courses.length,
                              itemBuilder: (context, index) {
                                return _buildListCard(
                                  context,
                                  provider.courses[index],
                                  primaryColor,
                                );
                              },
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.76,
                                  ),
                              itemCount: provider.courses.length,
                              itemBuilder: (context, index) {
                                return _buildGridCard(
                                  context,
                                  provider.courses[index],
                                  primaryColor,
                                );
                              },
                            ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  // ==============================================================
  // List Card
  // ==============================================================

  Widget _buildListCard(
    BuildContext context,
    Course course,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;

    final bool isEnrolled = course.isEnrolled;

    final bool hasDiscount =
        !isEnrolled &&
        course.pricing.hasActiveDiscount &&
        course.pricing.originalPrice > course.pricing.finalPrice;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: () => _navigateToCourse(context, course),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // ==================================================
              // صورة الكورس
              // ==================================================
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  course.coverImage.isNotEmpty
                      ? course.coverImage
                      : course.teacher.avatarUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // ==================================================
              // البيانات
              // ==================================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: textColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    Text(
                      course.teacher.fullName,
                      style: TextStyle(color: secondaryTextColor, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // ==================================================
                        // السعر
                        // ==================================================
                        if (!isEnrolled)
                          Expanded(
                            child: hasDiscount
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '\$${course.pricing.originalPrice.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: secondaryTextColor,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              decorationColor: Colors.red,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.red.withOpacity(
                                                0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              '-${course.pricing.discountPercentage.toStringAsFixed(0)}%',
                                              style: const TextStyle(
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: primaryColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                          ),

                        // ==================================================
                        // إذا كان مسجلاً لا يظهر سعر
                        // ==================================================
                        if (!isEnrolled) const SizedBox(width: 8),

                        // ==================================================
                        // الحالة
                        // ==================================================
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isEnrolled
                                ? Colors.green.withOpacity(0.1)
                                : primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isEnrolled ? 'Enrolled' : 'Enroll',
                            style: TextStyle(
                              color: isEnrolled ? Colors.green : primaryColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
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
      ),
    );
  }

  // ==============================================================
  // Grid Card
  // ==============================================================

  Widget _buildGridCard(
    BuildContext context,
    Course course,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;

    final bool isEnrolled = course.isEnrolled;

    final bool hasDiscount =
        !isEnrolled &&
        course.pricing.hasActiveDiscount &&
        course.pricing.originalPrice > course.pricing.finalPrice;

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: () => _navigateToCourse(context, course),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ==================================================
            // صورة
            // ==================================================
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: Image.network(
                        course.coverImage.isNotEmpty
                            ? course.coverImage
                            : course.teacher.avatarUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image),
                        ),
                      ),
                    ),
                  ),

                  // ==================================================
                  // الخصم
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
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  // ==================================================
                  // Enrolled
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
                          color: Colors.green.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Enrolled',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ==================================================
            // معلومات الكورس
            // ==================================================
            Padding(
              padding: const EdgeInsets.all(9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    course.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: textColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 5),

                  Text(
                    course.teacher.fullName,
                    style: TextStyle(color: secondaryTextColor, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 7),

                  // ==================================================
                  // السعر
                  // ==================================================
                  if (!isEnrolled)
                    hasDiscount
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '\$${course.pricing.originalPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: secondaryTextColor,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: Colors.red,
                                    ),
                                  ),

                                  const SizedBox(width: 5),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      '-${course.pricing.discountPercentage.toStringAsFixed(0)}%',
                                      style: const TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 2),

                              Text(
                                '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            '\$${course.pricing.finalPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCourse(BuildContext context, Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => CourseDetailsProvider(courseId: course.id),
          child: CourseDetailsScreen(courseId: course.id),
        ),
      ),
    );
  }
}
