import 'package:flutter/material.dart';
import 'package:learnova/state_mangment/home_page/filter_screen_provider.dart';
import 'package:provider/provider.dart';

class FilterScreen extends StatefulWidget {
  final String? searchQuery;

  const FilterScreen({Key? key, this.searchQuery}) : super(key: key);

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
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return ChangeNotifierProvider.value(
      value: context.read<FilterProvider>()..setSearchQuery(widget.searchQuery),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8FF),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: const Text(
            'Filters',
            style: TextStyle(
              color: Colors.black87,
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

                        // حقل النص للبحث (جديد)
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search keyword...',
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.grey.shade400,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          onChanged: (value) =>
                              provider.setSearchQuery(value.trim()),
                        ),

                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFE8E2F5), thickness: 1),
                        const SizedBox(height: 16),

                        // Course Status
                        const Text(
                          'Course Status',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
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
                          label: 'Inactive',
                          isSelected:
                              provider.selectedStatus ==
                              CourseStatusFilter.inactive,
                          onChanged: () => provider.setCourseStatus(
                            CourseStatusFilter.inactive,
                          ),
                        ),

                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFE8E2F5), thickness: 1),
                        const SizedBox(height: 16),

                        // Categories
                        const Text(
                          'Categories',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // زر All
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
                                  : Colors.white,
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
                                    : Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        // باقي التصنيفات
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
                                      : Colors.white,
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
                                        : Colors.black87,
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
                        const Divider(color: Color(0xFFE8E2F5), thickness: 1),
                        const SizedBox(height: 16),

                        // Price Range
                        const Text(
                          'Price Range',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: primaryColor,
                            inactiveTrackColor: const Color(0xFFEFE8FC),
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
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.0),
                              child: Text(
                                '-',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black45,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _buildPriceBox(
                                '\$  ${provider.priceRange.end.toInt()}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Apply Button
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Color(0xFFE8E2F5), width: 1),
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
                      onPressed: () {
                        Navigator.pop(context, provider.filters);
                      },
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

  // خيار مربع الاختيار
  Widget _buildCheckboxOption({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onChanged,
  }) {
    final primaryColor = Theme.of(context).primaryColor;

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
                side: const BorderSide(color: Colors.grey, width: 1.5),
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // مربع عرض السعر
  Widget _buildPriceBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F0FE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
