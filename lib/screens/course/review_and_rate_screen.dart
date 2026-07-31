import 'package:flutter/material.dart';
import 'package:learnova/state_mangment/course/review_provider.dart';
import 'package:provider/provider.dart';
import 'package:learnova/Models/courses/review_model.dart';

class ReviewAndRateScreen extends StatelessWidget {
  final int courseId;

  const ReviewAndRateScreen({super.key, required this.courseId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return ChangeNotifierProvider(
      create: (_) => ReviewAndRateProvider(courseId: courseId),
      child: Builder(
        builder: (ctx) {
          final provider = ctx.watch<ReviewAndRateProvider>();
          return Scaffold(
            backgroundColor: const Color(0xFFFAF8FF),
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: const Text(
                'Course Reviews',
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              centerTitle: false,
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showReviewDialog(ctx, provider),
              backgroundColor: primaryColor,
              elevation: 4,
              icon: const Icon(Icons.edit_note, color: Colors.white),
              label: const Text(
                'Write a Review',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            body: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('خطأ: ${provider.error}'),
                        ElevatedButton(
                          onPressed: () => provider.loadReviews(),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 10.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildRatingSummaryCard(primaryColor, provider),
                        const SizedBox(height: 20),
                        _buildFilterAndSortSection(ctx, provider, primaryColor),
                        const SizedBox(height: 16),
                        if (provider.reviews.isEmpty)
                          const Center(child: Text('لا توجد مراجعات بعد'))
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: provider.reviews.length,
                            itemBuilder: (context, index) {
                              final review = provider.reviews[index];
                              return _buildReviewCard(
                                context: context,
                                review: review,
                              );
                            },
                          ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  // نافذة كتابة تقييم (نفسها السابقة ولكن مع provider كـ parameter)
  void _showReviewDialog(BuildContext context, ReviewAndRateProvider provider) {
    int selectedRating = 5;
    TextEditingController reviewController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: const Text('Write a Review'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Rating:'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return IconButton(
                        icon: Icon(
                          i < selectedRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 36,
                        ),
                        onPressed: () {
                          setState(() {
                            selectedRating = i + 1;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reviewController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Share your experience (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final success = await provider.submitReview(
                      selectedRating,
                      reviewController.text.isNotEmpty
                          ? reviewController.text
                          : null,
                    );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'تم إرسال التقييم بنجاح'
                                : 'فشل في إرسال التقييم',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRatingSummaryCard(
    Color primaryColor,
    ReviewAndRateProvider provider,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            provider.averageRating.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final rating = provider.averageRating;
              final fullStars = rating.floor(); // النجوم المكتملة
              final hasHalf = (rating - fullStars) >= 0.5; // هل يوجد نصف نجمة؟

              if (index < fullStars) {
                return Icon(Icons.star_rounded, color: primaryColor, size: 24);
              } else if (index == fullStars && hasHalf) {
                return Icon(
                  Icons.star_half_rounded,
                  color: primaryColor,
                  size: 24,
                );
              } else {
                return Icon(
                  Icons.star_outline_rounded,
                  color: primaryColor,
                  size: 24,
                );
              }
            }),
          ),
          const SizedBox(height: 6),
          Text(
            'Based on ${provider.totalReviews} reviews',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          _buildRatingBar(
            '5 Star',
            provider.ratingDistribution[5] ?? 0,
            primaryColor,
          ),
          _buildRatingBar(
            '4 Star',
            provider.ratingDistribution[4] ?? 0,
            primaryColor,
          ),
          _buildRatingBar(
            '3 Star',
            provider.ratingDistribution[3] ?? 0,
            primaryColor,
          ),
          _buildRatingBar(
            '2 Star',
            provider.ratingDistribution[2] ?? 0,
            primaryColor,
          ),
          _buildRatingBar(
            '1 Star',
            provider.ratingDistribution[1] ?? 0,
            primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(String label, double value, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          SizedBox(
            width: 45,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: const Color(0xFFF3EDFC),
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterAndSortSection(
    BuildContext context,
    ReviewAndRateProvider provider,
    Color primaryColor,
  ) {
    final filters = [
      'All',
      '5 Stars',
      '4 Stars',
      '3 Stars',
      '2 Stars',
      '1 Star',
    ];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((filter) {
              final isSelected = provider.selectedFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  onTap: () => provider.setFilter(filter),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primaryColor
                          : const Color(0xFFEFE8FC),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : primaryColor,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F0FE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E2F5)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: provider.selectedSort,
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down, color: primaryColor),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              onChanged: (newValue) {
                if (newValue != null) provider.setSort(newValue);
              },
              items: <String>['Latest', 'Oldest', 'Highest Rating']
                  .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  })
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard({
    required BuildContext context,
    required ReviewModel review,
  }) {
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserAvatar(review, primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      review.timeAgo,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: primaryColor,
                    size: 18,
                  );
                }),
              ),
            ],
          ),
          if (review.reviewText != null && review.reviewText!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              review.reviewText!,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ],
          // تم حذف سطر الإعجابات بالكامل
        ],
      ),
    );
  }

  Widget _buildUserAvatar(ReviewModel review, Color primaryColor) {
    if (review.userImage.isNotEmpty) {
      return CircleAvatar(
        radius: 20,
        backgroundImage: NetworkImage(
          'http://10.0.2.2:8000/storage/${review.userImage}',
        ),
      );
    } else {
      final initials = review.userName
          .split(' ')
          .map((e) => e.isNotEmpty ? e[0] : '')
          .take(2)
          .join();
      return CircleAvatar(
        radius: 20,
        backgroundColor: const Color(0xFFEFE8FC),
        child: Text(
          initials,
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      );
    }
  }
}
