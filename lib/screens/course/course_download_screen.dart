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
    return Consumer<DownloadManagerProvider>(
      builder: (context, provider, _) {
        final lessons = provider.downloads
            .where((d) => d.courseId == courseId)
            .toList();

        return Scaffold(
          backgroundColor: const Color(0xFFFAF8FF),
          appBar: AppBar(title: Text(courseTitle)),
          body: lessons.isEmpty
              ? const Center(
                  child: Text(
                    'No lessons for this course.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lessons.length,
                  itemBuilder: (context, index) {
                    final item = lessons[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: item.thumbnailUrl.isNotEmpty
                              ? Image.network(
                                  item.thumbnailUrl,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 50,
                                  height: 50,
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.video_file),
                                ),
                        ),
                        title: Text(item.title),
                        subtitle: item.isCompleted
                            ? const Text('Downloaded')
                            : (item.isDownloading
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        LinearProgressIndicator(
                                          value: item.progress,
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Downloading...',
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    )
                                  : const Text('Pending')),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item.isCompleted)
                              IconButton(
                                icon: const Icon(
                                  Icons.play_circle_fill,
                                  color: Colors.green,
                                ),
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
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  provider.removeDownload(item.contentId),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
