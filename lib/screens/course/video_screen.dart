import 'package:flutter/material.dart';
import 'package:learnova/screens/course/general_download_screen.dart';
import 'package:learnova/state_mangment/course/video_screen_provider.dart';
import 'package:learnova/state_mangment/course/download_manager_provider.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:learnova/Models/courses/note_model.dart';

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
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;

    final downloadProvider = context.watch<DownloadManagerProvider>();
    final effectiveLocalPath =
        localPath ?? downloadProvider.getLocalPath(contentId);

    final isOnline = downloadProvider.isOnline;

    // ❌ إذا كان أوفلاين ولا يوجد ملف محلي، نعرض رسالة عدم التوفر
    if (!isOnline && effectiveLocalPath == null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: BackButton(color: primaryColor),
          title: Text(
            'Learnova',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 64, color: secondaryTextColor),
              const SizedBox(height: 16),
              Text(
                'This video is not available offline',
                style: TextStyle(
                  fontSize: 18,
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please download it first while online',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: secondaryTextColor),
              ),
            ],
          ),
        ),
      );
    }

    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.userModel?.id ?? 0;

    return ChangeNotifierProvider(
      create: (_) => VideoScreenProvider(
        playbackUrl: playbackUrl,
        lessonTitle: lessonTitle,
        lessonId: lessonId,
        localPath: effectiveLocalPath,
        currentUserId: currentUserId,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: BackButton(color: primaryColor),
          title: Text(
            'Learnova',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          actions: [
            // زر التحميل يظهر فقط عند الاتصال
            if (isOnline)
              Consumer<DownloadManagerProvider>(
                builder: (context, downloadProvider, child) {
                  final isDownloaded = downloadProvider.isDownloaded(contentId);
                  final isDownloading = downloadProvider.isDownloading(
                    contentId,
                  );
                  return IconButton(
                    icon: Icon(
                      isDownloaded
                          ? Icons.check_circle
                          : (isDownloading
                                ? Icons.downloading
                                : Icons.download),
                      color: isDownloaded
                          ? Colors.green
                          : (isDownloading ? Colors.orange : primaryColor),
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
              icon: Icon(Icons.notifications_none, color: textColor),
              onPressed: () {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CircleAvatar(
                backgroundColor: primaryColor,
                child: const Text(
                  'JD',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
        body: Consumer2<VideoScreenProvider, DownloadManagerProvider>(
          builder: (context, videoProvider, downloadProvider, child) {
            final newLocalPath = downloadProvider.getLocalPath(contentId);
            if (newLocalPath != null && videoProvider.localPath == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                videoProvider.setLocalPath(newLocalPath);
              });
            }

            if (videoProvider.isLoading) {
              return Center(
                child: CircularProgressIndicator(color: primaryColor),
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

                  // زر التحميل مع مؤشر التقدم يظهر فقط عند الاتصال
                  if (isOnline)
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
                          final downloadingItem = downloadProvider.downloads
                              .where(
                                (d) =>
                                    d.contentId == contentId && d.isDownloading,
                              )
                              .firstOrNull;
                          final isDownloading = downloadingItem != null;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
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
                                              ? 'Downloading... ${(downloadingItem.progress * 100).toStringAsFixed(0)}%'
                                              : 'Download for Offline'),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isDownloaded
                                        ? Colors.green
                                        : (isDownloading
                                              ? Colors.orange
                                              : primaryColor),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: (isDownloading || isDownloaded)
                                      ? null
                                      : () async {
                                          if (downloadProvider.isDownloading(
                                                contentId,
                                              ) ||
                                              downloadProvider.isDownloaded(
                                                contentId,
                                              )) {
                                            return;
                                          }
                                          try {
                                            await downloadProvider
                                                .startDownload(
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
                                                  content: Text(
                                                    'فشل التحميل: $e',
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                ),
                              ),
                              if (isDownloading) ...[
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: downloadingItem.progress,
                                  color: primaryColor,
                                  backgroundColor: primaryColor.withOpacity(
                                    0.1,
                                  ),
                                  minHeight: 6,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  downloadingItem.progressMessage ??
                                      '${(downloadingItem.progress * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondaryTextColor,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 16),

                  // عنوان الدرس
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
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              /*Text(
                                videoProvider.chapterTitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: secondaryTextColor,
                                ),
                              ),*/
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ✅ التبويبات والمحتوى يظهر فقط عند الاتصال
                  if (isOnline) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          _buildTabButton(
                            context,
                            videoProvider,
                            'My Notes',
                            0,
                            primaryColor,
                            textColor,
                            secondaryTextColor,
                          ),
                          _buildTabButton(
                            context,
                            videoProvider,
                            'Public comments',
                            1,
                            primaryColor,
                            textColor,
                            secondaryTextColor,
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, thickness: 1, color: dividerColor),
                    const SizedBox(height: 20),

                    if (videoProvider.selectedTabIndex == 0) ...[
                      _buildPrivateNotesSection(
                        context,
                        videoProvider,
                        primaryColor,
                        cardColor,
                        textColor,
                        secondaryTextColor,
                      ),
                    ] else ...[
                      _buildPublicNotesSection(
                        context,
                        videoProvider,
                        primaryColor,
                        cardColor,
                        textColor,
                        secondaryTextColor,
                      ),
                    ],
                  ],

                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      isOnline == false ? '(offline mode)' : '',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ✅ دالة مساعدة لبناء قسم الملاحظات الخاصة
  Widget _buildPrivateNotesSection(
    BuildContext context,
    VideoScreenProvider videoProvider,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Private Notes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    _showAddNoteDialog(context, videoProvider, true),
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: const Text(
                  'Add Note',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (videoProvider.isLoadingPrivateNotes)
          Center(child: CircularProgressIndicator(color: primaryColor))
        else if (videoProvider.privateNotesError != null)
          Center(
            child: Text(
              'Error: ${videoProvider.privateNotesError}',
              style: TextStyle(color: textColor),
            ),
          )
        else if (videoProvider.privateNotes.isEmpty)
          Center(
            child: Text(
              'لا توجد ملاحظات خاصة بعد',
              style: TextStyle(color: secondaryTextColor),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: videoProvider.privateNotes.length,
            itemBuilder: (context, index) {
              final note = videoProvider.privateNotes[index];
              return _buildNoteCard(
                videoProvider.formatDuration(
                  Duration(seconds: note.videoTimestampSeconds),
                ),
                note.noteText,
                note.lessonTitle,
                primaryColor,
                cardColor,
                textColor,
                secondaryTextColor,
                isOwner: videoProvider.isNoteOwner(note),
                studentName: note.studentName,
                studentAvatar: note.studentAvatar,
                timestampSeconds: note.videoTimestampSeconds,
                onTimestampTap: () {
                  videoProvider.seekToTimestamp(note.videoTimestampSeconds);
                },
                onMorePressed: () => _showNoteOptions(
                  context,
                  videoProvider,
                  note,
                  isPrivate: true,
                ),
              );
            },
          ),
      ],
    );
  }

  // ✅ دالة مساعدة لبناء قسم الملاحظات العامة
  Widget _buildPublicNotesSection(
    BuildContext context,
    VideoScreenProvider videoProvider,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Public Notes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    _showAddNoteDialog(context, videoProvider, false),
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: const Text(
                  'Add Note',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (videoProvider.isLoadingNotes)
          Center(child: CircularProgressIndicator(color: primaryColor))
        else if (videoProvider.notesError != null)
          Center(
            child: Text(
              'Error: ${videoProvider.notesError}',
              style: TextStyle(color: textColor),
            ),
          )
        else if (videoProvider.notes.isEmpty)
          Center(
            child: Text(
              'لا توجد ملاحظات عامة بعد',
              style: TextStyle(color: secondaryTextColor),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: videoProvider.notes.length,
            itemBuilder: (context, index) {
              final note = videoProvider.notes[index];
              return _buildNoteCard(
                videoProvider.formatDuration(
                  Duration(seconds: note.videoTimestampSeconds),
                ),
                note.noteText,
                note.lessonTitle,
                primaryColor,
                cardColor,
                textColor,
                secondaryTextColor,
                isOwner: videoProvider.isNoteOwner(note),
                studentName: note.studentName,
                studentAvatar: note.studentAvatar,
                timestampSeconds: note.videoTimestampSeconds,
                onTimestampTap: () {
                  videoProvider.seekToTimestamp(note.videoTimestampSeconds);
                },
                onMorePressed: () => _showNoteOptions(
                  context,
                  videoProvider,
                  note,
                  isPrivate: false,
                ),
              );
            },
          ),

        SizedBox(height: 24),
      ],
    );
  }

  String _formatBytes(int? bytes) {
    if (bytes == null) return '...';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  Widget _buildTabButton(
    BuildContext context,
    VideoScreenProvider provider,
    String title,
    int index,
    Color primaryColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    bool isSelected = provider.selectedTabIndex == index;
    return GestureDetector(
      onTap: () => provider.changeTab(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: isSelected
              ? Border(bottom: BorderSide(color: primaryColor, width: 2))
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? primaryColor : secondaryTextColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard(
    String timestamp,
    String description,
    String lessonTitle,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor, {
    required bool isOwner,
    required String studentName,
    required String? studentAvatar,
    required int timestampSeconds,
    required VoidCallback onMorePressed,
    required VoidCallback onTimestampTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryColor.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage:
                          studentAvatar != null && studentAvatar.isNotEmpty
                          ? NetworkImage(studentAvatar)
                          : null,
                      child: studentAvatar == null || studentAvatar.isEmpty
                          ? Icon(Icons.person, size: 16, color: primaryColor)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      studentName,
                      style: TextStyle(
                        fontSize: 12,
                        color: secondaryTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onTimestampTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.play_circle_outline,
                              size: 14,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              timestamp,
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isOwner) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 12,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'You',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                IconButton(
                  icon: Icon(
                    Icons.more_vert,
                    color: secondaryTextColor,
                    size: 20,
                  ),
                  onPressed: onMorePressed,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(fontSize: 14, color: textColor, height: 1.4),
            ),
            const SizedBox(height: 4),
            Text(
              lessonTitle,
              style: TextStyle(fontSize: 12, color: secondaryTextColor),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddNoteDialog(
    BuildContext context,
    VideoScreenProvider videoProvider,
    bool isPrivate,
  ) {
    final noteController = TextEditingController();
    final timestampController = TextEditingController();
    final currentPosition =
        videoProvider.playerController?.videoPlayerController?.value.position;
    timestampController.text = currentPosition != null
        ? currentPosition.inSeconds.toString()
        : '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final primaryColor = theme.primaryColor;
        final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
        final secondaryTextColor =
            theme.textTheme.bodySmall?.color ?? Colors.grey;
        final cardColor = theme.cardColor;

        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(
            isPrivate ? 'Add Private Note' : 'Add Public Note',
            style: TextStyle(color: textColor),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: noteController,
                maxLines: 3,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Enter your note...',
                  hintStyle: TextStyle(color: secondaryTextColor),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: timestampController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Video timestamp (seconds)',
                  labelStyle: TextStyle(color: secondaryTextColor),
                  hintText: 'e.g. 120',
                  hintStyle: TextStyle(color: secondaryTextColor),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: secondaryTextColor),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final noteText = noteController.text.trim();
                if (noteText.isEmpty) {
                  return;
                }
                final timestamp =
                    int.tryParse(timestampController.text.trim()) ?? 0;
                final success = isPrivate
                    ? await videoProvider.addPrivateNote(noteText, timestamp)
                    : await videoProvider.addPublicNote(noteText, timestamp);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Note added successfully'
                            : 'Failed to add note',
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showNoteOptions(
    BuildContext context,
    VideoScreenProvider provider,
    NoteModel note, {
    required bool isPrivate,
  }) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final cardColor = theme.cardColor;

    final isOwner = provider.isNoteOwner(note);
    debugPrint(
      '🔍 Show options - isOwner: $isOwner, isPrivate: $isPrivate, noteId: ${note.noteId}',
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isPrivate)
                ListTile(
                  leading: Icon(
                    Icons.bookmark_add_outlined,
                    color: primaryColor,
                  ),
                  title: Text(
                    'Add to My Private Notes',
                    style: TextStyle(color: textColor),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final success = await provider.copyNoteToPrivate(note);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success ? 'Added to private notes' : 'Failed',
                          ),
                        ),
                      );
                    }
                  },
                ),
              if (isOwner) ...[
                ListTile(
                  leading: Icon(Icons.edit, color: primaryColor),
                  title: Text('Edit Note', style: TextStyle(color: textColor)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showEditNoteDialog(context, provider, note, isPrivate);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline, color: Colors.red),
                  title: Text(
                    'Delete Note',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final success = isPrivate
                        ? await provider.deletePrivateNote(note)
                        : await provider.deletePublicNote(note);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success ? 'Note deleted' : 'Failed to delete',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showEditNoteDialog(
    BuildContext context,
    VideoScreenProvider provider,
    NoteModel note,
    bool isPrivate,
  ) {
    final noteController = TextEditingController(text: note.noteText);

    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final primaryColor = theme.primaryColor;
        final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
        final cardColor = theme.cardColor;

        return AlertDialog(
          backgroundColor: cardColor,
          title: Text('Edit Note', style: TextStyle(color: textColor)),
          content: TextField(
            controller: noteController,
            maxLines: 3,
            style: TextStyle(color: textColor),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newText = noteController.text.trim();
                if (newText.isNotEmpty) {
                  final success = isPrivate
                      ? await provider.updatePrivateNote(note, newText)
                      : await provider.updatePublicNote(note, newText);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success ? 'Note updated' : 'Update failed',
                        ),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
