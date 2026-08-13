import 'package:flutter/material.dart';
import 'package:learnova/state_mangment/home_page/filter_screen_provider.dart';
import 'package:provider/provider.dart';

class FilterScreen extends StatefulWidget {
  final String? searchQuery;

  const FilterScreen({super.key, this.searchQuery});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ استخراج ألوان الثيم الحالية
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;
    final appBarIconColor = theme.appBarTheme.iconTheme?.color ?? textColor;

    return ChangeNotifierProvider.value(
      value: context.read<FilterProvider>()..setSearchQuery(widget.searchQuery),
      child: Scaffold(
        backgroundColor: backgroundColor, // ✅ خلفية ديناميكية
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.close,
              color: appBarIconColor,
            ), // ✅ أيقونة ديناميكية
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: Text(
            'Filters',
            style: TextStyle(
              color: textColor, // ✅ نص ديناميكي
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            Consumer<FilterProvider>(
              builder: (context, provider, child) {
                return TextButton(
                  onPressed: () {
                    provider.resetFilters();
                    _searchController.clear();
                  },
                  child: Text(
                    'Reset',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Consumer<FilterProvider>(
          builder: (context, provider, child) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search keyword...',
                            hintStyle: TextStyle(color: secondaryTextColor),
                            prefixIcon: Icon(
                              Icons.search,
                              color: secondaryTextColor, // ✅ أيقونة ديناميكية
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: cardColor, // ✅ خلفية حقل البحث ديناميكية
                          ),
                          onChanged: (value) =>
                              provider.setSearchQuery(value.trim()),
                        ),
                        const SizedBox(height: 16),
                        Divider(
                          color: dividerColor,
                          thickness: 1,
                        ), // ✅ فاصل ديناميكي
                        const SizedBox(height: 16),

                        // Course Status
                        Text(
                          'Course Status',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textColor, // ✅ نص ديناميكي
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildCheckboxOption(
                          context: context,
                          label: 'All',
                          isSelected:
                              provider.selectedStatus == CourseStatusFilter.all,
                          onChanged: () =>
                              provider.setCourseStatus(CourseStatusFilter.all),
                        ),
                        _buildCheckboxOption(
                          context: context,
                          label: 'Active',
                          isSelected:
                              provider.selectedStatus ==
                              CourseStatusFilter.active,
                          onChanged: () => provider.setCourseStatus(
                            CourseStatusFilter.active,
                          ),
                        ),
                        _buildCheckboxOption(
                          context: context,
                          label: 'Completed',
                          isSelected:
                              provider.selectedStatus ==
                              CourseStatusFilter.completed,
                          onChanged: () => provider.setCourseStatus(
                            CourseStatusFilter.completed,
                          ),
                        ),
                        _buildCheckboxOption(
                          context: context,
                          label: 'Upcoming',
                          isSelected:
                              provider.selectedStatus ==
                              CourseStatusFilter.upcoming,
                          onChanged: () => provider.setCourseStatus(
                            CourseStatusFilter.upcoming,
                          ),
                        ),

                        const SizedBox(height: 16),
                        Divider(color: dividerColor, thickness: 1), // ✅
                        const SizedBox(height: 16),

                        // Categories
                        Text(
                          'Categories',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textColor, // ✅
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () => provider.selectAllCategories(),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: provider.selectedCategoryIds.isEmpty
                                  ? primaryColor
                                  : cardColor, // ✅ استخدام cardColor بدل الأبيض
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: provider.selectedCategoryIds.isEmpty
                                    ? primaryColor
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              'All',
                              style: TextStyle(
                                fontSize: 13,
                                color: provider.selectedCategoryIds.isEmpty
                                    ? Colors.white
                                    : textColor, // ✅ نص ديناميكي
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 10.0,
                          children: provider.categories.map((cat) {
                            final isSelected = provider.selectedCategoryIds
                                .contains(cat.id);
                            return InkWell(
                              onTap: () => provider.toggleCategory(cat.id),
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? primaryColor
                                      : cardColor, // ✅
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: isSelected
                                        ? primaryColor
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                child: Text(
                                  cat.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isSelected
                                        ? Colors.white
                                        : textColor, // ✅
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),
                        Divider(color: dividerColor, thickness: 1), // ✅
                        const SizedBox(height: 16),

                        // Price Range
                        Text(
                          'Price Range',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textColor, // ✅
                          ),
                        ),
                        const SizedBox(height: 8),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: primaryColor,
                            inactiveTrackColor: theme.dividerColor.withOpacity(
                              0.2,
                            ), // ✅ لون غير نشط ديناميكي
                            thumbColor: primaryColor,
                            overlayColor: primaryColor.withOpacity(0.1),
                            trackHeight: 4,
                            rangeThumbShape: const RoundRangeSliderThumbShape(
                              enabledThumbRadius: 10,
                            ),
                          ),
                          child: RangeSlider(
                            values: provider.priceRange,
                            min: provider.minPrice,
                            max: provider.maxPrice,
                            onChanged: (values) =>
                                provider.setPriceRange(values),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildPriceBox(
                                '\$  ${provider.priceRange.start.toInt()}',
                                cardColor,
                                textColor,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.0),
                              child: Text(
                                '-',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: secondaryTextColor, // ✅
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _buildPriceBox(
                                '\$  ${provider.priceRange.end.toInt()}',
                                cardColor,
                                textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor, // ✅
                    border: Border(
                      top: BorderSide(color: dividerColor, width: 1),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.pop(context, provider.filters),
                      child: const Text(
                        'Apply Filters',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCheckboxOption({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onChanged,
  }) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;

    return InkWell(
      onTap: onChanged,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: isSelected,
                activeColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(3),
                ),
                side: BorderSide(
                  color: Colors.grey.shade400, // ✅ يمكن تركه رمادي واضح
                  width: 1.5,
                ),
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: textColor, // ✅
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceBox(String text, Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: cardColor, // ✅ بدلاً من Color(0xFFF6F0FE)
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: textColor, // ✅
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
