// lib/services/video_download_service.dart
import 'dart:async';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class VideoDownloadService {
  BetterPlayerController? _controller;

  /// يبدأ تحميل فيديو عن طريق تشغيله بصوت مكتوم
  Future<void> downloadVideo({
    required String url,
    required Function(double) onProgress,
  }) async {
    // الحصول على التوكن لإرساله مع الطلب
    final token = await PrefHelper.getToken();
    final headers = <String, String>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    // إعداد مصدر البيانات مع كاش كبير
    final dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      url,
      cacheConfiguration: BetterPlayerCacheConfiguration(
        useCache: true,
        maxCacheSize: 500 * 1024 * 1024, // 500 ميغابايت
        maxCacheFileSize: 500 * 1024 * 1024,
      ),
      headers: headers,
    );

    // إنشاء مشغّل بدون واجهة تحكم
    _controller = BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: true,
        looping: false,
        fit: BoxFit.contain,
        controlsConfiguration: const BetterPlayerControlsConfiguration(
          showControls: false,
        ),
      ),
    );

    await _controller!.setupDataSource(dataSource);

    // كتم الصوت
    _controller!.videoPlayerController?.setVolume(0);

    // بدء التشغيل
    _controller!.play();

    final completer = Completer<void>();

    // الاستماع لتقدم التشغيل (وهو يمثل تقدم التحميل)
    _controller!.videoPlayerController?.addListener(() {
      final position = _controller!.videoPlayerController?.value.position;
      final duration = _controller!.videoPlayerController?.value.duration;
      if (position != null && duration != null && duration.inMilliseconds > 0) {
        final progress = position.inMilliseconds / duration.inMilliseconds;
        onProgress(progress);
        if (progress >= 1.0) {
          _controller?.pause();
          _controller?.dispose();
          _controller = null;
          completer.complete();
        }
      }
    });

    return completer.future;
  }
}
