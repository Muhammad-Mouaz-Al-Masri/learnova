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

  final Set<String> _subscribedChannels = {};

  // ============================================================
  // INIT
  // ============================================================

  Future<void> init() async {
    await connect();
  }

  // ============================================================
  // CONNECT
  // ============================================================

  Future<void> connect() async {
    if (_isConnected && _channel != null) {
      debugPrint('⚠️ Realtime already connected');

      return;
    }

    final token = await PrefHelper.getToken();

    if (token == null || token.isEmpty) {
      debugPrint('❌ Realtime: No token');

      return;
    }

    try {
      // --------------------------------------------------------
      // WebSocket host comes from ApiConfig
      // --------------------------------------------------------

      final webSocketHost = ApiConfig.webSocketHost;

      if (webSocketHost.isEmpty) {
        debugPrint('❌ Realtime: WebSocket host is empty');

        return;
      }

      final wsUrl =
          'ws://$webSocketHost:8080/app/mqsvcbuu6qrwmbxc8l31'
          '?protocol=7&client=flutter&version=1.0&flash=false';

      debugPrint('========================================');

      debugPrint('🔌 Connecting WebSocket...');

      debugPrint('🔌 URL: $wsUrl');

      debugPrint('🌐 API: ${ApiConfig.storageBaseUrl}');

      debugPrint('🌐 WebSocket Host: $webSocketHost');

      debugPrint('========================================');

      _socketIdCompleter = Completer<String>();

      _socketId = null;

      _channel = IOWebSocketChannel.connect(wsUrl);

      _channel!.stream.listen(
        (dynamic raw) {
          debugPrint('========================================');

          debugPrint('📩 RAW WEBSOCKET');

          debugPrint('$raw');

          debugPrint('========================================');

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

          _channel = null;

          _subscribedChannels.clear();

          debugPrint('🔌 WebSocket disconnected');
        },

        onError: (error) {
          _isConnected = false;

          debugPrint('❌ WebSocket error: $error');
        },

        cancelOnError: false,
      );

      _isConnected = true;

      debugPrint('========================================');

      debugPrint('✅ WEBSOCKET TCP CONNECTION CREATED');

      debugPrint('🌐 Host: $webSocketHost');

      debugPrint('🔌 Port: 8080');

      debugPrint('⏳ Waiting for Reverb socket_id...');

      debugPrint('========================================');
    } catch (e, stackTrace) {
      _isConnected = false;

      debugPrint('❌ WebSocket connect failed: $e');

      debugPrint('$stackTrace');
    }
  }

  // ============================================================
  // HANDLE RAW MESSAGE
  // ============================================================

  void _handleRawMessage(String raw) {
    try {
      debugPrint('📨 Parsing WebSocket message...');

      final decoded = jsonDecode(raw);

      if (decoded is! Map) {
        debugPrint('❌ WebSocket data is not a Map');

        return;
      }

      final Map<String, dynamic> data = Map<String, dynamic>.from(decoded);

      final String event = data['event']?.toString() ?? '';

      final String channel = data['channel']?.toString() ?? '';

      dynamic payload = data['data'];

      debugPrint('----------------------------------------');

      debugPrint('📨 EVENT: $event');

      debugPrint('📺 CHANNEL: $channel');

      debugPrint('📦 PAYLOAD TYPE: ${payload.runtimeType}');

      debugPrint('📦 PAYLOAD: $payload');

      debugPrint('----------------------------------------');

      // ========================================================
      // CONNECTION ESTABLISHED
      // ========================================================

      if (event == 'pusher:connection_established') {
        _handleConnectionEstablished(payload);

        return;
      }

      // ========================================================
      // SUBSCRIPTION SUCCESS
      // ========================================================

      if (event == 'pusher_internal:subscription_succeeded') {
        debugPrint('🎉 SUBSCRIPTION SUCCESS: $channel');

        if (channel.isNotEmpty) {
          _subscribedChannels.add(channel);
        }

        return;
      }

      // ========================================================
      // SUBSCRIPTION ERROR
      // ========================================================

      if (event == 'pusher:subscription_error') {
        debugPrint('❌ SUBSCRIPTION ERROR: $channel');

        debugPrint('❌ PAYLOAD: $payload');

        return;
      }

      // ========================================================
      // PONG
      // ========================================================

      if (event == 'pusher:pong') {
        debugPrint('🏓 Pusher pong');

        return;
      }

      // ========================================================
      // CHAT MESSAGE
      // ========================================================

      final bool isMessageSentEvent =
          event == 'MessageSent' ||
          event.endsWith(r'\MessageSent') ||
          event.endsWith('/MessageSent') ||
          event.endsWith('.MessageSent') ||
          event.contains('MessageSent');

      if (isMessageSentEvent) {
        debugPrint('🚨 MESSAGE SENT EVENT DETECTED');

        debugPrint('🚨 EVENT: $event');

        debugPrint('🚨 CHANNEL: $channel');

        final messageData = _decodePayload(payload);

        if (messageData == null) {
          debugPrint('❌ MessageSent payload could not be decoded');

          return;
        }

        debugPrint('💬 MESSAGE DATA: $messageData');

        onChatMessage?.call(channel, messageData);

        return;
      }

      // ========================================================
      // NOTIFICATIONS
      // ========================================================

      final bool isNotificationEvent =
          event == 'notification' ||
          event ==
              r'Illuminate\Notifications\Events\BroadcastNotificationCreated' ||
          event.endsWith('BroadcastNotificationCreated');

      if (isNotificationEvent) {
        debugPrint('🔔 NOTIFICATION EVENT');

        final notificationData = _decodePayload(payload);

        if (notificationData != null) {
          onNotification?.call(notificationData);
        }

        return;
      }

      // ========================================================
      // UNKNOWN EVENT
      // ========================================================

      debugPrint('ℹ️ Unknown WebSocket event: $event');
    } catch (e, stackTrace) {
      debugPrint('❌ WebSocket parse error: $e');

      debugPrint('$stackTrace');
    }
  }

  // ============================================================
  // CONNECTION ESTABLISHED
  // ============================================================

  void _handleConnectionEstablished(dynamic payload) {
    try {
      dynamic connectionData = payload;

      if (payload is String) {
        connectionData = jsonDecode(payload);
      }

      if (connectionData is Map) {
        final socketId = connectionData['socket_id']?.toString();

        if (socketId != null && socketId.isNotEmpty) {
          _socketId = socketId;

          debugPrint('🪪 SOCKET ID: $_socketId');

          if (_socketIdCompleter != null && !_socketIdCompleter!.isCompleted) {
            _socketIdCompleter!.complete(_socketId!);
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Failed to parse connection established: $e');
    }
  }

  // ============================================================
  // DECODE PAYLOAD
  // ============================================================

  dynamic _decodePayload(dynamic payload) {
    try {
      if (payload == null) {
        return null;
      }

      if (payload is Map) {
        return Map<String, dynamic>.from(payload);
      }

      if (payload is String) {
        if (payload.isEmpty) {
          return null;
        }

        final decoded = jsonDecode(payload);

        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }

        return decoded;
      }

      return payload;
    } catch (e) {
      debugPrint('❌ Failed to decode payload: $e');

      return null;
    }
  }

  // ============================================================
  // AUTH
  // ============================================================

  Future<Map<String, dynamic>?> _fetchAuth(String channelName) async {
    final token = await PrefHelper.getToken();

    if (token == null || token.isEmpty) {
      debugPrint('❌ Cannot authenticate channel: no token');

      return null;
    }

    if (_socketId == null || _socketId!.isEmpty) {
      try {
        await _socketIdCompleter?.future.timeout(const Duration(seconds: 10));
      } catch (e) {
        debugPrint('❌ Timeout waiting for socket_id: $e');
      }
    }

    if (_socketId == null || _socketId!.isEmpty) {
      debugPrint('❌ Cannot authenticate: socket_id is null');

      return null;
    }

    try {
      final dio = Dio();

      debugPrint('========================================');

      debugPrint('🔐 AUTHENTICATING PRIVATE CHANNEL');

      debugPrint('🔐 CHANNEL: $channelName');

      debugPrint('🔐 SOCKET ID: $_socketId');

      debugPrint(
        '🔐 AUTH URL: '
        '${ApiConfig.storageBaseUrl}/broadcasting/auth',
      );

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

      debugPrint(
        '🔐 AUTH STATUS: '
        '${response.statusCode}',
      );

      debugPrint(
        '🔐 AUTH RESPONSE: '
        '${response.data}',
      );

      debugPrint('========================================');

      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data);
      }

      return null;
    } catch (e) {
      debugPrint('❌ Channel authentication error: $e');

      return null;
    }
  }

  // ============================================================
  // SUBSCRIBE
  // ============================================================

  Future<void> _subscribe(String channelName) async {
    if (_channel == null || !_isConnected) {
      debugPrint('❌ Cannot subscribe: WebSocket not connected');

      return;
    }

    if (_subscribedChannels.contains(channelName)) {
      debugPrint('⚠️ Already subscribed to $channelName');

      return;
    }

    if (_socketId == null || _socketId!.isEmpty) {
      debugPrint('⏳ Waiting for socket_id...');

      try {
        await _socketIdCompleter?.future.timeout(const Duration(seconds: 10));
      } catch (e) {
        debugPrint('❌ Could not get socket_id: $e');

        return;
      }
    }

    final auth = await _fetchAuth(channelName);

    if (auth == null) {
      debugPrint('❌ Failed to authenticate $channelName');

      return;
    }

    final authValue = auth['auth'] ?? auth['auth_key'] ?? '';

    if (authValue.toString().isEmpty) {
      debugPrint('❌ Auth response missing auth');

      return;
    }

    final subscribeMessage = jsonEncode({
      'event': 'pusher:subscribe',

      'data': {'auth': authValue, 'channel': channelName},
    });

    debugPrint('📡 SUBSCRIBE REQUEST:');

    debugPrint(subscribeMessage);

    _channel!.sink.add(subscribeMessage);
  }

  // ============================================================
  // USER CHANNEL
  // ============================================================

  Future<void> subscribeToUserChannel(int userId) {
    return _subscribe('private-App.Models.User.$userId');
  }

  // ============================================================
  // CONVERSATION CHANNEL
  // ============================================================

  Future<void> subscribeToConversation(int conversationId) {
    return _subscribe('private-conversation.$conversationId');
  }

  // ============================================================
  // UNSUBSCRIBE
  // ============================================================

  Future<void> unsubscribeFromConversation(int conversationId) async {
    if (_channel == null) {
      return;
    }

    final channelName = 'private-conversation.$conversationId';

    final message = jsonEncode({
      'event': 'pusher:unsubscribe',

      'data': {'channel': channelName},
    });

    _channel!.sink.add(message);

    _subscribedChannels.remove(channelName);

    debugPrint('🔌 Unsubscribed from $channelName');

    onChatMessage = null;
  }

  // ============================================================
  // DISCONNECT
  // ============================================================

  Future<void> disconnect() async {
    try {
      await _channel?.sink.close();
    } catch (_) {}

    _channel = null;

    _isConnected = false;

    _socketId = null;

    _socketIdCompleter = null;

    _subscribedChannels.clear();

    debugPrint('🔌 Realtime disconnected');
  }
}
