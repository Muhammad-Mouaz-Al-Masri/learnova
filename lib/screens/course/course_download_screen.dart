import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learnova/state_mangment/course/download_manager_provider.dart';
import 'package:learnova/screens/course/video_screen.dart';

class CourseDownloadScreen extends StatelessWidget {
  final int courseId;
  final String courseTitle;

  const CourseDownloadScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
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

    return Consumer<DownloadManagerProvider>(
      builder: (context, provider, _) {
        final isOnline = provider.isOnline;

        // ✅ جلب جميع الفيديوهات (مكتملة + قيد التحميل)
        final lessons = provider.downloads
            .where(
              (d) => d.courseTitle == courseTitle || d.courseId == courseId,
            )
            .toList();

        debugPrint('📥 Lessons for "$courseTitle": ${lessons.length}');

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
                  courseTitle,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                // ✅ مؤشر وضع الأوفلاين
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
          ),
          body: lessons.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOnline
                            ? Icons.video_library_outlined
                            : Icons.cloud_off,
                        size: 64,
                        color: secondaryTextColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No lessons for this course.',
                        style: TextStyle(
                          fontSize: 16,
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (!isOnline) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Download videos while online to watch offline',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: secondaryTextColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lessons.length,
                  itemBuilder: (context, index) {
                    final item = lessons[index];
                    return _buildLessonCard(
                      context,
                      item,
                      primaryColor,
                      cardColor,
                      textColor,
                      secondaryTextColor,
                      dividerColor,
                      provider,
                      isOnline,
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildLessonCard(
    BuildContext context,
    DownloadItem item,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    Color dividerColor,
    DownloadManagerProvider provider,
    bool isOnline,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: dividerColor),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 50,
            height: 50,
            color: primaryColor.withOpacity(0.1),
            child: Icon(Icons.video_file, color: primaryColor),
          ),
        ),
        title: Text(
          item.title,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
        ),
        subtitle: _buildSubtitle(item, primaryColor, secondaryTextColor),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ زر التشغيل يظهر فقط عند اكتمال التحميل
            if (item.isCompleted)
              IconButton(
                icon: Icon(Icons.play_circle_fill, color: Colors.green),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VideoScreen(
                        playbackUrl: '',
                        lessonTitle: item.title,
                        lessonId: item.contentId,
                        contentId: item.contentId,
                        courseId: item.courseId,
                        courseTitle: item.courseTitle,
                        localPath: item.localPath,
                      ),
                    ),
                  );
                },
              ),
            // ✅ زر الحذف يظهر دائماً (حتى في وضع الأوفلاين)
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => provider.removeDownload(item.contentId),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtitle(
    DownloadItem item,
    Color primaryColor,
    Color secondaryTextColor,
  ) {
    if (item.isCompleted) {
      return Text(
        'Downloaded ✓',
        style: TextStyle(color: Colors.green, fontSize: 12),
      );
    } else if (item.isDownloading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: item.progress,
            color: primaryColor,
            backgroundColor: primaryColor.withOpacity(0.1),
          ),
          const SizedBox(height: 4),
          Text(
            item.progressMessage ??
                'Downloading... ${(item.progress * 100).toStringAsFixed(0)}%',
            style: TextStyle(fontSize: 12, color: secondaryTextColor),
          ),
        ],
      );
    } else {
      return Text(
        'Pending',
        style: TextStyle(fontSize: 12, color: secondaryTextColor),
      );
    }
  }
}
