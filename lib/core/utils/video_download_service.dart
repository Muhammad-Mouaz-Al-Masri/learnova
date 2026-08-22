import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class VideoQuality {
  final String label;
  final String playlistUrl;
  final int? width;
  final int? height;
  final int? bandwidth;

  VideoQuality({
    required this.label,
    required this.playlistUrl,
    this.width,
    this.height,
    this.bandwidth,
  });

  @override
  String toString() {
    return '$label -> $playlistUrl';
  }
}

class VideoDownloadService {
  final Dio _dio = Dio();

  late PersistCookieJar _cookieJar;

  VideoDownloadService() {
    _cookieJar = PersistCookieJar(storage: FileStorage(_cookiePath()));

    _dio.interceptors.add(CookieManager(_cookieJar));
  }

  String _cookiePath() {
    return '${Directory.systemTemp.path}/.cookies/';
  }

  // ============================================================
  // الحصول على Headers
  // ============================================================

  Future<Map<String, String>> _getHeaders() async {
    final token = await PrefHelper.getToken();

    final headers = <String, String>{};

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // ============================================================
  // تنظيف الرابط
  // ============================================================

  String _sanitizeUrl(String url) {
    return url.replaceAll('//videos', '/videos');
  }

  // ============================================================
  // تحميل محتوى m3u8
  // ============================================================

  Future<String> _fetchContent(String url, Map<String, String> headers) async {
    final response = await _dio.get(
      url,
      options: Options(headers: headers, responseType: ResponseType.plain),
    );

    return response.data.toString();
  }

  // ============================================================
  // استخراج الجودات من master.m3u8
  // ============================================================

  Future<List<VideoQuality>> getAvailableQualities({
    required String url,
  }) async {
    try {
      final sanitizedUrl = _sanitizeUrl(url);

      final headers = await _getHeaders();

      debugPrint('🎬 Reading master.m3u8');

      final masterContent = await _fetchContent(sanitizedUrl, headers);

      final qualities = <VideoQuality>[];

      final lines = LineSplitter.split(
        masterContent,
      ).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

      for (int i = 0; i < lines.length; i++) {
        final line = lines[i];

        if (!line.startsWith('#EXT-X-STREAM-INF')) {
          continue;
        }

        // --------------------------------------------
        // استخراج Resolution
        // --------------------------------------------

        int? width;
        int? height;

        final resolutionMatch = RegExp(
          r'RESOLUTION=(\d+)x(\d+)',
        ).firstMatch(line);

        if (resolutionMatch != null) {
          width = int.tryParse(resolutionMatch.group(1)!);

          height = int.tryParse(resolutionMatch.group(2)!);
        }

        // --------------------------------------------
        // استخراج Bandwidth
        // --------------------------------------------

        int? bandwidth;

        final bandwidthMatch = RegExp(r'BANDWIDTH=(\d+)').firstMatch(line);

        if (bandwidthMatch != null) {
          bandwidth = int.tryParse(bandwidthMatch.group(1)!);
        }

        // --------------------------------------------
        // البحث عن Playlist بعد EXT-X-STREAM-INF
        // --------------------------------------------

        String? playlistPath;

        for (int j = i + 1; j < lines.length; j++) {
          final nextLine = lines[j];

          if (nextLine.startsWith('#')) {
            continue;
          }

          playlistPath = nextLine;
          break;
        }

        if (playlistPath == null) {
          continue;
        }

        // --------------------------------------------
        // تحويل الرابط النسبي إلى رابط كامل
        // --------------------------------------------

        final playlistUrl = Uri.parse(
          sanitizedUrl,
        ).resolve(playlistPath).toString();

        // --------------------------------------------
        // اسم الجودة
        // --------------------------------------------

        String label;

        if (height != null) {
          label = '${height}p';
        } else if (width != null) {
          label = '${width}w';
        } else {
          label = 'Quality ${qualities.length + 1}';
        }

        qualities.add(
          VideoQuality(
            label: label,
            playlistUrl: playlistUrl,
            width: width,
            height: height,
            bandwidth: bandwidth,
          ),
        );
      }

      // ترتيب من الأقل إلى الأعلى
      qualities.sort((a, b) {
        final aHeight = a.height ?? 0;
        final bHeight = b.height ?? 0;

        return aHeight.compareTo(bHeight);
      });

      debugPrint(
        '🎬 Available qualities: '
        '${qualities.map((e) => e.label).join(', ')}',
      );

      return qualities;
    } catch (e) {
      debugPrint('❌ Failed to get video qualities: $e');

      rethrow;
    }
  }

  // ============================================================
  // تحميل الفيديو بجودة واحدة
  // ============================================================

  Future<String?> downloadVideo({
    required String url,
    required int contentId,

    // مثال:
    // 720p
    //
    // إذا كانت null سيتم اختيار أعلى جودة
    String? quality,

    Function(double, int?, int?, String?)? onProgress,
  }) async {
    try {
      final sanitizedUrl = _sanitizeUrl(url);

      final headers = await _getHeaders();

      // ========================================================
      // مجلد الفيديو
      // ========================================================

      final dir = await getTemporaryDirectory();

      final videoDir = Directory('${dir.path}/video_$contentId');

      if (!videoDir.existsSync()) {
        videoDir.createSync(recursive: true);
      }

      debugPrint('📁 Download directory: ${videoDir.path}');

      // ========================================================
      // تحميل master.m3u8
      // ========================================================

      debugPrint('⬇️ Fetching master.m3u8...');

      final masterContent = await _fetchContent(sanitizedUrl, headers);

      final masterLocalPath = '${videoDir.path}/master.m3u8';

      await File(masterLocalPath).writeAsString(masterContent);

      // ========================================================
      // استخراج الجودات
      // ========================================================

      final qualities = await getAvailableQualities(url: sanitizedUrl);

      if (qualities.isEmpty) {
        throw Exception('No video qualities found in master.m3u8');
      }

      // ========================================================
      // اختيار الجودة
      // ========================================================

      VideoQuality selectedQuality;

      if (quality == null || quality.isEmpty) {
        // أعلى جودة
        selectedQuality = qualities.last;

        debugPrint(
          '🎯 No quality selected. '
          'Using highest: ${selectedQuality.label}',
        );
      } else {
        final matchingQuality = qualities.where(
          (q) => q.label.toLowerCase() == quality.toLowerCase(),
        );

        if (matchingQuality.isEmpty) {
          // إذا لم نجد الجودة المطلوبة
          // نستخدم أعلى جودة موجودة

          selectedQuality = qualities.last;

          debugPrint(
            '⚠️ Requested quality $quality '
            'not found. Using ${selectedQuality.label}',
          );
        } else {
          selectedQuality = matchingQuality.first;

          debugPrint(
            '🎯 Selected quality: '
            '${selectedQuality.label}',
          );
        }
      }

      // ========================================================
      // إنشاء مجلد الجودة
      // ========================================================

      final qualityDir = Directory('${videoDir.path}/${selectedQuality.label}');

      if (!qualityDir.existsSync()) {
        qualityDir.createSync(recursive: true);
      }

      // ========================================================
      // تحميل Playlist الخاصة بالجودة فقط
      // ========================================================

      final playlistUrl = selectedQuality.playlistUrl;

      debugPrint('⬇️ Playlist URL: $playlistUrl');

      final playlistContent = await _fetchContent(playlistUrl, headers);

      final playlistFile = File('${qualityDir.path}/index.m3u8');

      await playlistFile.writeAsString(playlistContent);

      // ========================================================
      // استخراج ملفات TS
      // ========================================================

      final tsPaths = LineSplitter.split(playlistContent)
          .map((line) => line.trim())
          .where(
            (line) =>
                line.isNotEmpty && !line.startsWith('#') && _isMediaFile(line),
          )
          .toList();

      if (tsPaths.isEmpty) {
        throw Exception('No media segments found in playlist');
      }

      debugPrint(
        '📊 Quality ${selectedQuality.label} '
        'contains ${tsPaths.length} segments',
      );

      // ========================================================
      // تحميل TS
      // ========================================================

      int downloadedTsFiles = 0;

      final totalTsFiles = tsPaths.length;

      for (final tsPath in tsPaths) {
        final tsUrl = Uri.parse(playlistUrl).resolve(tsPath).toString();

        // --------------------------------------------
        // اسم الملف
        // --------------------------------------------

        final tsFileName = _getSafeFileName(tsPath);

        final tsFile = File('${qualityDir.path}/$tsFileName');

        // --------------------------------------------
        // إذا كان موجودًا لا نعيد تحميله
        // --------------------------------------------

        if (tsFile.existsSync()) {
          downloadedTsFiles++;

          final progress = downloadedTsFiles / totalTsFiles;

          onProgress?.call(
            progress.clamp(0.0, 1.0),
            null,
            null,
            'Part $downloadedTsFiles '
            'of $totalTsFiles • 100%',
          );

          continue;
        }

        // --------------------------------------------
        // تحميل TS
        // --------------------------------------------

        final response = await _dio.get<List<int>>(
          tsUrl,
          options: Options(headers: headers, responseType: ResponseType.bytes),
          onReceiveProgress: (received, total) {
            final partProgress = total > 0 ? received / total : 0.0;

            final overallProgress =
                (downloadedTsFiles + partProgress) / totalTsFiles;

            onProgress?.call(
              overallProgress.clamp(0.0, 1.0),
              total > 0 ? total : null,
              received,
              'Part '
              '${downloadedTsFiles + 1} '
              'of $totalTsFiles • '
              '${(partProgress * 100).toStringAsFixed(0)}%',
            );
          },
        );

        final bytes = response.data;

        if (bytes == null || bytes.isEmpty) {
          throw Exception('Empty TS file: $tsUrl');
        }

        await tsFile.writeAsBytes(bytes, flush: true);

        downloadedTsFiles++;

        final overallProgress = downloadedTsFiles / totalTsFiles;

        onProgress?.call(
          overallProgress.clamp(0.0, 1.0),
          null,
          null,
          'Part '
          '$downloadedTsFiles '
          'of $totalTsFiles • 100%',
        );
      }

      // ========================================================
      // التحقق من وجود playlist
      // ========================================================

      if (!playlistFile.existsSync()) {
        debugPrint('❌ Playlist not found');

        return null;
      }

      // ========================================================
      // إنشاء playlist محلية قابلة للتشغيل
      // ========================================================

      final localPlaylistContent = _createLocalPlaylist(
        playlistContent,
        qualityDir,
      );

      await playlistFile.writeAsString(localPlaylistContent);

      debugPrint('✅ Download completed');

      debugPrint('🎬 Quality: ${selectedQuality.label}');

      debugPrint('📁 Playlist: ${playlistFile.path}');

      onProgress?.call(1.0, null, null, 'Completed • ${selectedQuality.label}');

      return playlistFile.path;
    } catch (e) {
      debugPrint('❌ Download error: $e');

      return null;
    }
  }

  // ============================================================
  // التحقق من نوع ملف Media
  // ============================================================

  bool _isMediaFile(String path) {
    final lower = path.toLowerCase();

    return lower.endsWith('.ts') ||
        lower.endsWith('.m4s') ||
        lower.endsWith('.aac') ||
        lower.endsWith('.mp4') ||
        lower.endsWith('.webvtt') ||
        lower.endsWith('.vtt');
  }

  // ============================================================
  // استخراج اسم ملف آمن
  // ============================================================

  String _getSafeFileName(String path) {
    try {
      final uri = Uri.parse(path);

      if (uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.last;
      }
    } catch (_) {}

    return path.split('/').last;
  }

  // ============================================================
  // تعديل Playlist لتشير إلى الملفات المحلية
  // ============================================================

  String _createLocalPlaylist(String originalContent, Directory qualityDir) {
    final lines = LineSplitter.split(originalContent);

    final result = <String>[];

    for (final line in lines) {
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        result.add(line);
        continue;
      }

      // --------------------------------------------
      // ملفات TS / Media
      // --------------------------------------------

      if (!trimmed.startsWith('#') && _isMediaFile(trimmed)) {
        final fileName = _getSafeFileName(trimmed);

        result.add(fileName);

        continue;
      }

      // --------------------------------------------
      // URI داخل بعض Tags
      // مثل subtitles أو keys
      // --------------------------------------------

      final uriMatch = RegExp(r'URI="([^"]+)"').firstMatch(trimmed);

      if (uriMatch != null) {
        final uri = uriMatch.group(1)!;

        if (_isMediaFile(uri)) {
          final fileName = _getSafeFileName(uri);

          result.add(trimmed.replaceFirst('URI="$uri"', 'URI="$fileName"'));

          continue;
        }
      }

      result.add(line);
    }

    return result.join('\n');
  }
}
