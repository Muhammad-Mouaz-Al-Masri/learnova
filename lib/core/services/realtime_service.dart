// lib/core/services/realtime_service.dart

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/core/utils/pref_helper.dart';

class RealtimeService {
  static final RealtimeService _instance = RealtimeService._();
  static RealtimeService get instance => _instance;

  RealtimeService._();

  WebSocketChannel? _channel;
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  String? _socketId;
  Completer<String>? _socketIdCompleter;

  Function(String channel, dynamic data)? onChatMessage;
  Function(dynamic data)? onNotification;

  Future<void> init() async => connect();

  Future<void> connect() async {
    if (_isConnected) return;

    final token = await PrefHelper.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('❌ Realtime: No token');
      return;
    }

    try {
      final ip = ApiConfig.storageBaseUrl
          .replaceFirst('http://', '')
          .split(':')
          .first;

      // المنفذ 8080 كما تم ضبطه في Reverb
      final wsUrl =
          'ws://$ip:8080/app/mqsvcbuu6qrwmbxc8l31'
          '?protocol=7&client=flutter&version=1.0&flash=false';

      _socketIdCompleter = Completer<String>();

      _channel = IOWebSocketChannel.connect(wsUrl);

      _channel!.stream.listen(
        (dynamic raw) {
          debugPrint('📩 RAW: $raw (type: ${raw.runtimeType})');

          String dataStr;
          if (raw is String) {
            dataStr = raw;
          } else if (raw is List<int>) {
            dataStr = utf8.decode(raw);
          } else {
            dataStr = raw.toString();
          }

          _handleRawMessage(dataStr);
        },
        onDone: () {
          _isConnected = false;
          debugPrint('🔌 WebSocket disconnected');
        },
        onError: (e) {
          debugPrint('❌ WebSocket error: $e');
          _isConnected = false;
        },
      );

      _isConnected = true;
      debugPrint('🔌 WebSocket connected to $ip:8080');
    } catch (e) {
      debugPrint('❌ WebSocket connect failed: $e');
    }
  }

  void _handleRawMessage(String raw) {
    try {
      debugPrint('📨 Parsing: $raw');
      final data = json.decode(raw);
      final event = data['event'] as String? ?? '';
      final channel = data['channel'] as String? ?? '';
      final payload = data['data'];

      debugPrint('📨 Event: $event on $channel');

      if (event == 'pusher:connection_established') {
        if (payload is String) {
          final parsed = json.decode(payload);
          _socketId = parsed['socket_id'] as String?;
        } else if (payload is Map) {
          _socketId = payload['socket_id'] as String?;
        }

        if (_socketId != null && _socketId!.isNotEmpty) {
          debugPrint('🪪 Socket ID: $_socketId');
          if (_socketIdCompleter != null && !_socketIdCompleter!.isCompleted) {
            _socketIdCompleter!.complete(_socketId!);
          }
        }
        return;
      }

      // ✅ التعامل مع اسم الحدث الكامل (مع النطاق) أو البسيط
      if (event == 'MessageSent' || event.endsWith('MessageSent')) {
        dynamic messageData = payload;
        if (payload is String) {
          try {
            messageData = json.decode(payload);
          } catch (e) {
            debugPrint('❌ Failed to decode message data: $e');
            return;
          }
        }
        onChatMessage?.call(channel, messageData);
      }
      // ✅ معالجة الإشعارات بأسماء مختلفة
      else if (event == 'notification' ||
          event ==
              'Illuminate\\Notifications\\Events\\BroadcastNotificationCreated' ||
          event.endsWith('BroadcastNotificationCreated')) {
        dynamic notificationData = payload;
        if (payload is String) {
          try {
            notificationData = json.decode(payload);
          } catch (e) {
            debugPrint('❌ Failed to decode notification data: $e');
            return;
          }
        }
        onNotification?.call(notificationData);
      }
    } catch (e) {
      debugPrint('❌ Parse error: $e');
    }
  }

  Future<Map<String, dynamic>?> _fetchAuth(String channelName) async {
    final token = await PrefHelper.getToken();
    if (token == null) return null;

    if (_socketId == null || _socketId!.isEmpty) {
      try {
        await _socketIdCompleter?.future.timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint('❌ Timeout waiting for socket_id: $e');
      }
    }

    try {
      final dio = Dio();
      final response = await dio.post(
        '${ApiConfig.storageBaseUrl}/broadcasting/auth',
        data: {'channel_name': channelName, 'socket_id': _socketId ?? ''},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      return response.data;
    } catch (e) {
      debugPrint('❌ Auth error: $e');
      return null;
    }
  }

  Future<void> _subscribe(String channelName) async {
    if (_channel == null) return;

    final auth = await _fetchAuth(channelName);
    if (auth == null) {
      debugPrint('❌ Failed to get auth for $channelName');
      return;
    }

    final authValue = auth['auth'] ?? auth['auth_key'] ?? '';
    if (authValue.isEmpty) {
      debugPrint('❌ Auth response missing auth field');
      return;
    }

    final subscribeMessage = json.encode({
      'event': 'pusher:subscribe',
      'data': {'auth': authValue, 'channel': channelName},
    });

    _channel!.sink.add(subscribeMessage);
    debugPrint('✅ Subscribed to $channelName');
  }

  Future<void> subscribeToUserChannel(int userId) =>
      _subscribe('private-App.Models.User.$userId');

  Future<void> subscribeToConversation(int conversationId) =>
      _subscribe('private-conversation.$conversationId');

  Future<void> unsubscribeFromConversation(int conversationId) async {
    if (_channel == null) return;
    final message = json.encode({
      'event': 'pusher:unsubscribe',
      'data': {'channel': 'private-conversation.$conversationId'},
    });
    _channel!.sink.add(message);
    onChatMessage = null;
  }

  Future<void> disconnect() async {
    await _channel?.sink.close();
    _channel = null;
    _isConnected = false;
    _socketId = null;
    _socketIdCompleter = null;
  }
  
}
