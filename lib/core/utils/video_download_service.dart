import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class VideoDownloadService {
  final Dio _dio = Dio();
  late PersistCookieJar _cookieJar;

  VideoDownloadService() {
    _cookieJar = PersistCookieJar(storage: FileStorage(_cookiePath()));
    _dio.interceptors.add(CookieManager(_cookieJar));
  }

  String _cookiePath() => '${Directory.systemTemp.path}/.cookies/';
  Future<String?> downloadVideo({
    required String url,
    required int contentId,
    Function(double, int?, int?, String?)? onProgress,
  }) async {
    try {
      final sanitizedUrl = url.replaceAll('//videos', '/videos');
      final token = await PrefHelper.getToken();
      final headers = <String, String>{};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final dir = await getTemporaryDirectory();
      final videoDir = Directory('${dir.path}/video_$contentId');
      if (!videoDir.existsSync()) {
        videoDir.createSync(recursive: true);
      }

      debugPrint('📁 Download directory: ${videoDir.path}');

      // تحميل master.m3u8
      final masterContent = await _fetchContent(sanitizedUrl, headers);
      final masterLocalPath = '${videoDir.path}/master.m3u8';
      await File(masterLocalPath).writeAsString(masterContent);

      // استخراج جميع مسارات m3u8
      final m3u8Paths = <String>{};
      for (final line in LineSplitter.split(masterContent)) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) {
          final uriMatch = RegExp(r'URI="([^"]+)"').firstMatch(trimmed);
          if (uriMatch != null) {
            final uri = uriMatch.group(1)!;
            if (uri.contains('.m3u8')) {
              m3u8Paths.add(uri);
            }
          }
          continue;
        }
        if (trimmed.contains('.m3u8')) {
          m3u8Paths.add(trimmed);
        }
      }

      // ✅ حساب إجمالي جميع ملفات .ts أولاً
      int totalAllTsFiles = 0;
      final allTsFilesByPlaylist = <String, List<String>>{};

      for (final relativePath in m3u8Paths) {
        final fullUrl = Uri.parse(
          sanitizedUrl,
        ).resolve(relativePath).toString();
        final content = await _fetchContent(fullUrl, headers);
        final tsLines = LineSplitter.split(content)
            .where(
              (line) =>
                  line.trim().isNotEmpty &&
                  !line.trim().startsWith('#') &&
                  line.contains('.ts'),
            )
            .map((line) => line.trim())
            .toList();
        allTsFilesByPlaylist[relativePath] = tsLines;
        totalAllTsFiles += tsLines.length;
      }

      debugPrint('📊 Total TS files: $totalAllTsFiles');

      // ✅ تحميل جميع الملفات
      int downloadedAllTsFiles = 0;

      for (final entry in allTsFilesByPlaylist.entries) {
        final relativePath = entry.key;
        final tsLines = entry.value;
        final fullUrl = Uri.parse(
          sanitizedUrl,
        ).resolve(relativePath).toString();

        // حفظ ملف m3u8
        final content = await _fetchContent(fullUrl, headers);
        final file = File('${videoDir.path}/$relativePath');
        await file.writeAsString(content);

        for (final tsPath in tsLines) {
          final tsUrl = Uri.parse(fullUrl).resolve(tsPath).toString();
          final tsFileName = Uri.parse(tsPath).pathSegments.last;

          final tsFile = File('${videoDir.path}/$tsFileName');
          if (!tsFile.existsSync()) {
            final tsBytes = await _dio.get(
              tsUrl,
              options: Options(
                headers: headers,
                responseType: ResponseType.bytes,
              ),
              onReceiveProgress: (received, total) {
                if (onProgress != null) {
                  // ✅ النسبة داخل الجزء الحالي
                  final partProgress = total > 0 ? received / total : 0;
                  // ✅ التقدم الكلي
                  final overallProgress =
                      (downloadedAllTsFiles + partProgress) / totalAllTsFiles;

                  onProgress(
                    overallProgress.clamp(0.0, 1.0),
                    total > 0 ? total : null,
                    received,
                    'Part ${downloadedAllTsFiles + 1} of $totalAllTsFiles • ${(partProgress * 100).toStringAsFixed(0)}%',
                  );
                }
              },
            );
            await tsFile.writeAsBytes(tsBytes.data);
          }
          downloadedAllTsFiles++;

          if (onProgress != null) {
            final overallProgress = downloadedAllTsFiles / totalAllTsFiles;
            onProgress(
              overallProgress.clamp(0.0, 1.0),
              null,
              null,
              'Part $downloadedAllTsFiles of $totalAllTsFiles • 100%',
            );
          }
        }
      }

      final masterFile = File(masterLocalPath);
      if (!masterFile.existsSync()) {
        debugPrint('❌ master.m3u8 not found after download');
        return null;
      }

      debugPrint('✅ All files downloaded to $videoDir');
      return masterLocalPath;
    } catch (e) {
      debugPrint('❌ Download error: $e');
      return null;
    }
  }

  Future<String> _fetchContent(String url, Map<String, String> headers) async {
    final response = await _dio.get(url, options: Options(headers: headers));
    return response.data.toString();
  }
}
