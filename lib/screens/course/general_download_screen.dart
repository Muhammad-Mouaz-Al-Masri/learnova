import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:learnova/theme/theme.dart';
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

        // ============================================================
        // SYNC DIALOG
        // ============================================================

        if (provider.isSyncingProgress) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showSyncDialog(context);
          });
        }

        // ============================================================
        // GROUP DOWNLOADS BY COURSE
        // ============================================================

        final groupedByCourse = <String, List<DownloadItem>>{};

        for (var item in downloads) {
          final courseTitle = item.courseTitle.isNotEmpty
              ? item.courseTitle
              : context.tr('other_downloads');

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

          // ==========================================================
          // APP BAR
          // ==========================================================
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,

            leading: Text(
              '',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),

            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('my_downloads'),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),

                if (!isOnline)
                  Text(
                    context.tr('offline_mode'),
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),

            actions: [
              // ========================================================
              // SYNC BUTTON
              // ========================================================
              IconButton(
                icon: provider.isSyncingProgress
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync, color: Colors.blue),

                tooltip: context.tr('sync_progress'),

                onPressed: () {
                  provider.syncProgressNow();
                },
              ),

              // ========================================================
              // DELETE ALL
              // ========================================================
              if (downloads.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep, color: Colors.red),
                  onPressed: () {
                    _clearAll(context, provider);
                  },
                ),
            ],
          ),

          // ==========================================================
          // BODY
          // ==========================================================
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
                            ? context.tr('no_downloads_yet')
                            : context.tr('no_offline_videos'),
                        style: TextStyle(
                          fontSize: 18,
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        isOnline
                            ? context.tr('downloaded_videos_appear_here')
                            : context.tr('connect_download_offline'),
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

  // ================================================================
  // SYNC DIALOG
  // ================================================================

  void _showSyncDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Consumer<DownloadManagerProvider>(
          builder: (context, provider, child) {
            // ========================================================
            // SYNC COMPLETED
            // ========================================================

            if (!provider.isSyncingProgress) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),

                title: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),

                    const SizedBox(width: 8),

                    Text(context.tr('sync_completed')),
                  ],
                ),

                content: Text(
                  context.tr('offline_progress_saved'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),

                actions: [
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },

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

                      child: Text(context.tr('ok')),
                    ),
                  ),
                ],
              );
            }

            // ========================================================
            // SYNCING
            // ========================================================

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),

              title: Row(
                children: [
                  const Icon(Icons.sync, color: Colors.blue),

                  const SizedBox(width: 8),

                  Text(context.tr('syncing_progress')),
                ],
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),

                  const SizedBox(height: 16),

                  Text(
                    context.tr('saving_offline_progress'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ================================================================
  // COURSE CARD
  // ================================================================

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
              // ======================================================
              // ICON
              // ======================================================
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

              // ======================================================
              // COURSE INFORMATION
              // ======================================================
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
                        // ==================================================
                        // TOTAL VIDEOS
                        // ==================================================
                        const Icon(Icons.video_library_outlined, size: 14),

                        const SizedBox(width: 4),

                        Flexible(
                          child: Text(
                            context.tr(
                              'video_count',
                              namedArgs: {'count': group.totalCount.toString()},
                            ),

                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryTextColor,
                            ),

                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // ==================================================
                        // DOWNLOADING
                        // ==================================================
                        if (group.downloadingCount > 0) ...[
                          const SizedBox(width: 8),

                          const Icon(
                            Icons.downloading,
                            size: 14,
                            color: Colors.orange,
                          ),

                          const SizedBox(width: 4),

                          Flexible(
                            child: Text(
                              context.tr(
                                'downloading_count',
                                namedArgs: {
                                  'count': group.downloadingCount.toString(),
                                },
                              ),

                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                              ),

                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],

                        // ==================================================
                        // COMPLETED
                        // ==================================================
                        if (group.completedCount > 0) ...[
                          const SizedBox(width: 8),

                          const Icon(
                            Icons.check_circle_outline,
                            size: 14,
                            color: Colors.green,
                          ),

                          const SizedBox(width: 4),

                          Flexible(
                            child: Text(
                              context.tr(
                                'completed_count',
                                namedArgs: {
                                  'count': group.completedCount.toString(),
                                },
                              ),

                              style: const TextStyle(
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

  // ================================================================
  // CLEAR ALL DOWNLOADS
  // ================================================================

  void _clearAll(BuildContext context, DownloadManagerProvider provider) {
    showDialog(
      context: context,

      builder: (ctx) => AlertDialog(
        title: Text(context.tr('clear_all_downloads')),

        content: Text(context.tr('remove_all_downloaded_videos')),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },

            child: Text(context.tr('cancel')),
          ),

          TextButton(
            onPressed: () {
              for (var d in List.from(provider.downloads)) {
                provider.removeDownload(d.contentId);
              }

              Navigator.pop(ctx);
            },

            child: Text(
              context.tr('clear'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// COURSE GROUP
// ================================================================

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
