import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  // ============================================================
  // Default Servers
  // ============================================================

  static const String defaultLocalServer = 'http://192.168.1.102:8000';

  static const String defaultOnlineServer =
      'https://swirl-prankish-disprove.ngrok-free.dev';

  static const String defaultLocalWebSocketHost = '192.168.1.102';

  static const String defaultOnlineWebSocketHost = '192.168.1.102';

  // ============================================================
  // SharedPreferences Keys
  // ============================================================

  static const String _localServerKey = 'local_server_url';

  static const String _onlineServerKey = 'online_server_url';

  static const String _baseUrlKey = 'api_base_url';

  static const String _storageKey = 'api_storage_base_url';

  static const String _serverTypeKey = 'server_type';

  static const String _webSocketHostKey = 'websocket_host';

  // ============================================================
  // Current Configuration
  // ============================================================

  static String localServer = defaultLocalServer;

  static String onlineServer = defaultOnlineServer;

  static String webSocketHost = defaultOnlineWebSocketHost;

  static String baseUrl = '$defaultOnlineServer/api/';

  static String storageBaseUrl = defaultOnlineServer;

  static String serverType = 'online';

  // ============================================================
  // Load configuration
  // ============================================================

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    // ----------------------------------------------------------
    // Local Server
    // ----------------------------------------------------------

    final savedLocal = prefs.getString(_localServerKey);

    if (savedLocal != null && savedLocal.isNotEmpty) {
      localServer = savedLocal;
    }

    // ----------------------------------------------------------
    // Online Server
    // ----------------------------------------------------------

    final savedOnline = prefs.getString(_onlineServerKey);

    if (savedOnline != null && savedOnline.isNotEmpty) {
      onlineServer = savedOnline;
    }

    // ----------------------------------------------------------
    // Current API URL
    // ----------------------------------------------------------

    final savedBaseUrl = prefs.getString(_baseUrlKey);

    if (savedBaseUrl != null && savedBaseUrl.isNotEmpty) {
      baseUrl = savedBaseUrl;
    }

    // ----------------------------------------------------------
    // Current Storage URL
    // ----------------------------------------------------------

    final savedStorageUrl = prefs.getString(_storageKey);

    if (savedStorageUrl != null && savedStorageUrl.isNotEmpty) {
      storageBaseUrl = savedStorageUrl;
    }

    // ----------------------------------------------------------
    // Current Server Type
    // ----------------------------------------------------------

    final savedServerType = prefs.getString(_serverTypeKey);

    if (savedServerType != null && savedServerType.isNotEmpty) {
      serverType = savedServerType;
    }

    // ----------------------------------------------------------
    // WebSocket Host
    // ----------------------------------------------------------

    final savedWebSocketHost = prefs.getString(_webSocketHostKey);

    if (savedWebSocketHost != null && savedWebSocketHost.isNotEmpty) {
      webSocketHost = savedWebSocketHost;
    }
  }

  // ============================================================
  // Normalize Server URL
  // ============================================================

  static String normalizeServerUrl(String url) {
    String result = url.trim();

    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }

    // Remove /api if user entered it
    if (result.endsWith('/api')) {
      result = result.substring(0, result.length - 4);

      while (result.endsWith('/')) {
        result = result.substring(0, result.length - 1);
      }
    }

    // Add protocol if missing
    if (!result.startsWith('http://') && !result.startsWith('https://')) {
      result = 'http://$result';
    }

    return result;
  }

  // ============================================================
  // Normalize WebSocket Host
  // ============================================================

  static String normalizeWebSocketHost(String value) {
    String result = value.trim();

    result = result
        .replaceFirst('http://', '')
        .replaceFirst('https://', '')
        .replaceFirst('ws://', '')
        .replaceFirst('wss://', '');

    // Remove trailing slash
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }

    return result;
  }

  // ============================================================
  // Save Local Server
  // ============================================================

  static Future<void> saveLocalServer({
    required String serverUrl,
    required String websocketHost,
  }) async {
    final normalizedServer = normalizeServerUrl(serverUrl);

    final normalizedWebSocketHost = normalizeWebSocketHost(websocketHost);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_localServerKey, normalizedServer);

    await _setCurrentServer(
      serverUrl: normalizedServer,
      websocketHost: normalizedWebSocketHost,
      type: 'local',
    );

    localServer = normalizedServer;

    webSocketHost = normalizedWebSocketHost;
  }

  // ============================================================
  // Save Online / NGROK Server
  // ============================================================

  static Future<void> saveOnlineServer({
    required String serverUrl,
    required String websocketHost,
  }) async {
    final normalizedServer = normalizeServerUrl(serverUrl);

    final normalizedWebSocketHost = normalizeWebSocketHost(websocketHost);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_onlineServerKey, normalizedServer);

    await _setCurrentServer(
      serverUrl: normalizedServer,
      websocketHost: normalizedWebSocketHost,
      type: 'online',
    );

    onlineServer = normalizedServer;

    webSocketHost = normalizedWebSocketHost;
  }

  // ============================================================
  // Set Current Server
  // ============================================================

  static Future<void> _setCurrentServer({
    required String serverUrl,
    required String websocketHost,
    required String type,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final apiUrl = '$serverUrl/api/';

    await prefs.setString(_baseUrlKey, apiUrl);

    await prefs.setString(_storageKey, serverUrl);

    await prefs.setString(_serverTypeKey, type);

    await prefs.setString(_webSocketHostKey, websocketHost);

    baseUrl = apiUrl;

    storageBaseUrl = serverUrl;

    serverType = type;

    webSocketHost = websocketHost;
  }

  // ============================================================
  // Use Local Server
  // ============================================================

  static Future<void> useLocalServer() async {
    await saveLocalServer(serverUrl: localServer, websocketHost: webSocketHost);
  }

  // ============================================================
  // Use Online Server
  // ============================================================

  static Future<void> useOnlineServer() async {
    await saveOnlineServer(
      serverUrl: onlineServer,
      websocketHost: webSocketHost,
    );
  }

  // ============================================================
  // Has Configuration
  // ============================================================

  static Future<bool> hasServerConfiguration() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.containsKey(_serverTypeKey);
  }

  // ============================================================
  // Clear Configuration
  // ============================================================

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_localServerKey);
    await prefs.remove(_onlineServerKey);

    await prefs.remove(_baseUrlKey);
    await prefs.remove(_storageKey);

    await prefs.remove(_serverTypeKey);

    await prefs.remove(_webSocketHostKey);

    localServer = defaultLocalServer;

    onlineServer = defaultOnlineServer;

    webSocketHost = defaultOnlineWebSocketHost;

    baseUrl = '$defaultOnlineServer/api/';

    storageBaseUrl = defaultOnlineServer;

    serverType = 'online';
  }
}
