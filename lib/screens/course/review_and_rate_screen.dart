import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart'; // ✅ إضافة
import 'package:learnova/state_mangment/course/review_provider.dart';
import 'package:provider/provider.dart';
import 'package:learnova/Models/courses/review_model.dart';

class ReviewAndRateScreen extends StatelessWidget {
  final int courseId;
  final bool isEnrolled;

  const ReviewAndRateScreen({
    super.key,
    required this.courseId,
    required this.isEnrolled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;

    return ChangeNotifierProvider(
      create: (_) =>
          ReviewAndRateProvider(courseId: courseId, isEnrolled: isEnrolled),
      child: Builder(
        builder: (ctx) {
          final provider = ctx.watch<ReviewAndRateProvider>();
          return Scaffold(
            backgroundColor: backgroundColor,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: textColor),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: Text(
                'Course Reviews',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              centerTitle: false,
            ),
            floatingActionButton: isEnrolled
                ? FloatingActionButton.extended(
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
                  )
                : null,
            body: provider.isLoading
                ? Center(child: CircularProgressIndicator(color: primaryColor))
                : provider.error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Error: ${provider.error}',
                          style: TextStyle(color: textColor),
                        ),
                        ElevatedButton(
                          onPressed: () => provider.loadReviews(),
                          child: const Text('Retry'),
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
                        if (!isEnrolled)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'You must be enrolled in this course to write a review.',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        _buildRatingSummaryCard(
                          primaryColor,
                          provider,
                          cardColor,
                          textColor,
                          secondaryTextColor,
                        ),
                        const SizedBox(height: 20),
                        _buildFilterAndSortSection(
                          ctx,
                          provider,
                          primaryColor,
                          cardColor,
                          textColor,
                          secondaryTextColor,
                        ),
                        const SizedBox(height: 16),
                        if (provider.reviews.isEmpty)
                          Center(
                            child: Text(
                              'No reviews yet',
                              style: TextStyle(color: secondaryTextColor),
                            ),
                          )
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
                                primaryColor: primaryColor,
                                cardColor: cardColor,
                                textColor: textColor,
                                secondaryTextColor: secondaryTextColor,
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

  void _showReviewDialog(BuildContext context, ReviewAndRateProvider provider) {
    int selectedRating = 5;
    TextEditingController reviewController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final primaryColor = theme.primaryColor;
        final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
        final secondaryTextColor =
            theme.textTheme.bodySmall?.color ?? Colors.grey;
        final cardColor = theme.cardColor;

        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              backgroundColor: cardColor,
              title: Text('Write a Review', style: TextStyle(color: textColor)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Rating:', style: TextStyle(color: textColor)),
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
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      hintText: 'Share your experience (optional)',
                      hintStyle: TextStyle(color: secondaryTextColor),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: secondaryTextColor),
                  ),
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
                                ? 'Review submitted successfully'
                                : 'Failed to submit review',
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
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: cardColor,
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
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: textColor,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final rating = provider.averageRating;
              final fullStars = rating.floor();
              final hasHalf = (rating - fullStars) >= 0.5;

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
            style: TextStyle(
              fontSize: 12,
              color: secondaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          _buildRatingBar(
            '5 Star',
            provider.ratingDistribution[5] ?? 0,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
          _buildRatingBar(
            '4 Star',
            provider.ratingDistribution[4] ?? 0,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
          _buildRatingBar(
            '3 Star',
            provider.ratingDistribution[3] ?? 0,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
          _buildRatingBar(
            '2 Star',
            provider.ratingDistribution[2] ?? 0,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
          _buildRatingBar(
            '1 Star',
            provider.ratingDistribution[1] ?? 0,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(
    String label,
    double value,
    Color primaryColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          SizedBox(
            width: 45,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: textColor,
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
                backgroundColor: primaryColor.withOpacity(0.1),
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
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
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
                          : primaryColor.withOpacity(0.1),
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

        // إظهار الترتيب فقط عند All
        if (provider.selectedFilter == 'All') ...[
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: secondaryTextColor.withOpacity(0.3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: provider.selectedSort,
                isExpanded: true,
                icon: Icon(Icons.keyboard_arrow_down, color: primaryColor),
                style: TextStyle(
                  fontSize: 14,
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
                onChanged: (newValue) {
                  if (newValue != null) {
                    provider.setSort(newValue);
                  }
                },
                items: const [
                  DropdownMenuItem<String>(
                    value: 'Highest Rating',
                    child: Text('Highest Rating'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'Lowest Rating',
                    child: Text('Lowest Rating'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReviewCard({
    required BuildContext context,
    required ReviewModel review,
    required Color primaryColor,
    required Color cardColor,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: secondaryTextColor.withOpacity(0.2)),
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
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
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
              style: TextStyle(fontSize: 13, color: textColor, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserAvatar(ReviewModel review, Color primaryColor) {
    if (review.userImage.isNotEmpty) {
      return CircleAvatar(
        radius: 20,
        backgroundImage: NetworkImage(
          '${ApiConfig.storageBaseUrl}/storage/${review.userImage}', // ✅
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
        backgroundColor: primaryColor.withOpacity(0.1),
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
