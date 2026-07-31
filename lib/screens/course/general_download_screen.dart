import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learnova/state_mangment/course/download_manager_provider.dart';
import 'package:learnova/screens/course/video_screen.dart';

class GeneralDownloadScreen extends StatelessWidget {
  const GeneralDownloadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DownloadManagerProvider>(
      builder: (context, provider, child) {
        final downloads = provider.downloads;
        return Scaffold(
          backgroundColor: const Color(0xFFFAF8FF),
          appBar: AppBar(
            title: const Text('My Downloads'),
            actions: [
              if (downloads.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () => _clearAll(context, provider),
                ),
            ],
          ),
          body: downloads.isEmpty
              ? const Center(
                  child: Text(
                    'No downloads yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: downloads.length,
                  itemBuilder: (context, index) {
                    final item = downloads[index];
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
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: item.isDownloading
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  LinearProgressIndicator(value: item.progress),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Downloading...',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              )
                            : Text(
                                item.courseTitle.isNotEmpty
                                    ? item.courseTitle
                                    : 'Downloaded',
                                style: const TextStyle(fontSize: 12),
                              ),
                        trailing: item.isCompleted
                            ? IconButton(
                                icon: const Icon(
                                  Icons.play_circle_fill,
                                  color: Colors.green,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => VideoScreen(
                                        playbackUrl: '', // غير مهم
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
                              )
                            : (item.isDownloading
                                  ? const SizedBox.shrink()
                                  : IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => provider.removeDownload(
                                        item.contentId,
                                      ),
                                    )),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  void _clearAll(BuildContext context, DownloadManagerProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all downloads?'),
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
