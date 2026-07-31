import 'package:flutter/material.dart';
import 'package:learnova/screens/course/general_download_screen.dart';
import 'package:learnova/state_mangment/course/video_screen_provider.dart';
import 'package:learnova/state_mangment/course/download_manager_provider.dart';
import 'package:provider/provider.dart';
import 'package:better_player_plus/better_player_plus.dart';

class VideoScreen extends StatelessWidget {
  final String playbackUrl;
  final String lessonTitle;
  final int lessonId;
  final int courseId;
  final String courseTitle;
  final int contentId;
  final String? localPath;

  const VideoScreen({
    super.key,
    required this.playbackUrl,
    required this.lessonTitle,
    required this.lessonId,
    this.courseId = 0,
    required this.contentId,
    this.courseTitle = '',
    this.localPath,
  });

  @override
  Widget build(BuildContext context) {
    final downloadProvider = context.watch<DownloadManagerProvider>();
    // إذا كان هناك مسار محلي من شاشة التحميلات، استخدمه مباشرة
    final effectiveLocalPath =
        localPath ?? downloadProvider.getLocalPath(contentId);

    return ChangeNotifierProvider(
      create: (_) => VideoScreenProvider(
        playbackUrl: playbackUrl,
        lessonTitle: lessonTitle,
        lessonId: lessonId,
        localPath: effectiveLocalPath,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF8FF),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const BackButton(color: Color(0xFF6200EE)),
          title: const Text(
            'Learnova',
            style: TextStyle(
              color: Color(0xFF6200EE),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          actions: [
            // زر التحميل العلوي (لون محسّن)
            Consumer<DownloadManagerProvider>(
              builder: (context, downloadProvider, child) {
                final isDownloaded = downloadProvider.isDownloaded(contentId);
                final isDownloading = downloadProvider.downloads.any(
                  (d) => d.contentId == contentId && d.isDownloading,
                );
                return IconButton(
                  icon: Icon(
                    isDownloaded
                        ? Icons.check_circle
                        : (isDownloading ? Icons.downloading : Icons.download),
                    color: isDownloaded
                        ? Colors.green
                        : (isDownloading
                              ? Colors.orange
                              : const Color(0xFF7C4DFF)), // بنفسجي واضح
                  ),
                  onPressed: () async {
                    if (isDownloading || isDownloaded) return;
                    try {
                      await downloadProvider.startDownload(
                        contentId: contentId,
                        title: lessonTitle,
                        thumbnailUrl: '',
                        durationSeconds: 0,
                        courseId: courseId,
                        courseTitle: courseTitle,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('بدأ التحميل')),
                        );
                        // انتقل إلى شاشة التحميلات ليرى المستخدم التقدم
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GeneralDownloadScreen(),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('فشل التحميل: $e')),
                        );
                      }
                    }
                  },
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.black87),
              onPressed: () {},
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: CircleAvatar(
                backgroundColor: Color(0xFF7A56F5),
                child: Text(
                  'JD',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
        body: Consumer2<VideoScreenProvider, DownloadManagerProvider>(
          builder: (context, videoProvider, downloadProvider, child) {
            // عند اكتمال التحميل وتوفر مسار محلي، نحدث المشغل
            final newLocalPath = downloadProvider.getLocalPath(contentId);
            if (newLocalPath != null && videoProvider.localPath == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                videoProvider.setLocalPath(newLocalPath);
              });
            }

            if (videoProvider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.purple),
              );
            }

            if (videoProvider.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off, color: Colors.red[300], size: 64),
                      const SizedBox(height: 16),
                      Text(
                        videoProvider.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => videoProvider.retry(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // مشغل الفيديو
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: videoProvider.playerController != null
                        ? BetterPlayer(
                            controller: videoProvider.playerController!,
                          )
                        : Container(color: Colors.black),
                  ),
                  // زر التحميل البارز
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Consumer<DownloadManagerProvider>(
                      builder: (context, downloadProvider, _) {
                        final isDownloaded = downloadProvider.isDownloaded(
                          contentId,
                        );
                        final isDownloading = downloadProvider.downloads.any(
                          (d) => d.contentId == contentId && d.isDownloading,
                        );
                        return SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            icon: Icon(
                              isDownloaded
                                  ? Icons.check_circle
                                  : (isDownloading
                                        ? Icons.downloading
                                        : Icons.download),
                            ),
                            label: Text(
                              isDownloaded
                                  ? 'Downloaded'
                                  : (isDownloading
                                        ? 'Downloading...'
                                        : 'Download for Offline'),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDownloaded
                                  ? Colors.green
                                  : (isDownloading
                                        ? Colors.orange
                                        : const Color(0xFF6200EE)),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: (isDownloading || isDownloaded)
                                ? null
                                : () async {
                                    try {
                                      await downloadProvider.startDownload(
                                        contentId: contentId,
                                        title: lessonTitle,
                                        thumbnailUrl: '',
                                        durationSeconds: 0,
                                        courseId: courseId,
                                        courseTitle: courseTitle,
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('بدأ التحميل'),
                                          ),
                                        );
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const GeneralDownloadScreen(),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text('فشل التحميل: $e'),
                                          ),
                                        );
                                      }
                                    }
                                  },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // عنوان الدرس والمعلومات
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                videoProvider.lessonTitle,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                videoProvider.chapterTitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // زر الترجمة
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Subtitles',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(width: 4),
                              SizedBox(
                                height: 20,
                                width: 35,
                                child: Switch(
                                  value: videoProvider.subtitlesEnabled,
                                  activeThumbColor: const Color(0xFF6200EE),
                                  onChanged: videoProvider.toggleSubtitles,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // التبويبات
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _buildTabButton(context, videoProvider, 'Overview', 0),
                        _buildTabButton(context, videoProvider, 'Notes', 1),
                        _buildTabButton(context, videoProvider, 'Community', 2),
                      ],
                    ),
                  ),
                  const Divider(height: 1, thickness: 1),
                  const SizedBox(height: 20),
                  // محتوى التبويبات (Notes فقط)
                  if (videoProvider.selectedTabIndex == 1) ...[
                    // يمكنك إضافة محتوى الملاحظات كما كان سابقاً
                  ],
                  const SizedBox(height: 24),
                  // قسم تقدم الموديول
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Module Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // ... باقي المحتوى كما كان
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabButton(
    BuildContext context,
    VideoScreenProvider provider,
    String title,
    int index,
  ) {
    bool isSelected = provider.selectedTabIndex == index;
    return GestureDetector(
      onTap: () => provider.changeTab(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: isSelected
              ? const Border(
                  bottom: BorderSide(color: Color(0xFF6200EE), width: 2),
                )
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF6200EE) : Colors.grey,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
