import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learnova/state_mangment/course/download_manager_provider.dart';
import 'package:learnova/screens/course/course_download_screen.dart';

class GeneralDownloadScreen extends StatelessWidget {
  const GeneralDownloadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;

    return Consumer<DownloadManagerProvider>(
      builder: (context, provider, child) {
        final downloads = provider.downloads;
        final isOnline = provider.isOnline;

        // ✅ إظهار نافذة المزامنة
        if (provider.isSyncingProgress) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showSyncDialog(context);
          });
        }

        // ✅ تجميع حسب عنوان الكورس
        final groupedByCourse = <String, List<DownloadItem>>{};
        for (var item in downloads) {
          final courseTitle = item.courseTitle.isNotEmpty
              ? item.courseTitle
              : 'Other Downloads';

          if (!groupedByCourse.containsKey(courseTitle)) {
            groupedByCourse[courseTitle] = [];
          }
          groupedByCourse[courseTitle]!.add(item);
        }

        final courseGroups = <CourseGroup>[];
        for (var entry in groupedByCourse.entries) {
          final items = entry.value;
          final completedCount = items.where((d) => d.isCompleted).length;
          final downloadingCount = items.where((d) => d.isDownloading).length;
          final firstItem = items.first;

          courseGroups.add(
            CourseGroup(
              courseId: firstItem.courseId,
              courseTitle: entry.key,
              items: items,
              completedCount: completedCount,
              downloadingCount: downloadingCount,
              totalCount: items.length,
            ),
          );
        }

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Downloads',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                if (!isOnline)
                  Text(
                    'Offline Mode',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            actions: [
              // ✅ زر المزامنة اليدوية
              IconButton(
                icon: provider.isSyncingProgress
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.sync, color: Colors.blue),
                tooltip: 'Sync progress',
                onPressed: () => provider.syncProgressNow(),
              ),
              if (downloads.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.delete_sweep, color: Colors.red),
                  onPressed: () => _clearAll(context, provider),
                ),
            ],
          ),
          body: downloads.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOnline
                            ? Icons.download_for_offline_outlined
                            : Icons.cloud_off,
                        size: 64,
                        color: secondaryTextColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isOnline
                            ? 'No downloads yet'
                            : 'No offline videos available',
                        style: TextStyle(
                          fontSize: 18,
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isOnline
                            ? 'Your downloaded videos will appear here'
                            : 'Connect to internet and download videos to watch offline',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: courseGroups.length,
                  itemBuilder: (context, index) {
                    final group = courseGroups[index];
                    return _buildCourseCard(
                      context,
                      group,
                      primaryColor,
                      cardColor,
                      textColor,
                      secondaryTextColor,
                      dividerColor,
                    );
                  },
                ),
        );
      },
    );
  }

  // ✅ نافذة المزامنة المنبثقة مع زر OK
  void _showSyncDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Consumer<DownloadManagerProvider>(
          builder: (context, provider, child) {
            if (!provider.isSyncingProgress) {
              // ✅ اكتملت المزامنة - عرض زر OK
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Sync Completed'),
                  ],
                ),
                content: const Text(
                  'Your offline progress has been saved successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                actions: [
                  Center(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('OK'),
                    ),
                  ),
                ],
              );
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(Icons.sync, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Syncing Progress'),
                ],
              ),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Saving your offline progress...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCourseCard(
    BuildContext context,
    CourseGroup group,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    Color dividerColor,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: dividerColor),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseDownloadScreen(
                courseId: group.courseId,
                courseTitle: group.courseTitle,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.play_lesson_outlined,
                  color: primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.courseTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.video_library_outlined,
                          size: 14,
                          color: secondaryTextColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${group.totalCount} videos',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (group.downloadingCount > 0) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.downloading,
                            size: 14,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${group.downloadingCount} downloading',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (group.completedCount > 0) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.check_circle_outline,
                            size: 14,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${group.completedCount} done',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: secondaryTextColor, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _clearAll(BuildContext context, DownloadManagerProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all downloads?'),
        content: const Text('This will remove all downloaded videos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              for (var d in List.from(provider.downloads)) {
                provider.removeDownload(d.contentId);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class CourseGroup {
  final int courseId;
  final String courseTitle;
  final List<DownloadItem> items;
  final int completedCount;
  final int downloadingCount;
  final int totalCount;

  CourseGroup({
    required this.courseId,
    required this.courseTitle,
    required this.items,
    required this.completedCount,
    required this.downloadingCount,
    required this.totalCount,
  });
}
