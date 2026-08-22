import 'package:flutter/material.dart';

import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/screens/start/splash_screen.dart';

class IpConfigScreen extends StatefulWidget {
  const IpConfigScreen({super.key});

  @override
  State<IpConfigScreen> createState() => _IpConfigScreenState();
}

class _IpConfigScreenState extends State<IpConfigScreen> {
  // ============================================================
  // Controllers
  // ============================================================

  late TextEditingController _localIpController;

  late TextEditingController _onlineNgrokController;

  late TextEditingController _onlineWebSocketIpController;

  // ============================================================
  // State
  // ============================================================

  bool _isSaving = false;

  String? _selectedServer;

  @override
  void initState() {
    super.initState();

    // ----------------------------------------------------------
    // Local IP
    // ----------------------------------------------------------

    _localIpController = TextEditingController(
      text: _extractHost(ApiConfig.localServer),
    );

    // ----------------------------------------------------------
    // NGROK URL
    // ----------------------------------------------------------

    _onlineNgrokController = TextEditingController(
      text: ApiConfig.onlineServer,
    );

    // ----------------------------------------------------------
    // WebSocket IP
    // ----------------------------------------------------------

    _onlineWebSocketIpController = TextEditingController(
      text: ApiConfig.webSocketHost,
    );

    // ----------------------------------------------------------
    // Current server
    // ----------------------------------------------------------

    _selectedServer = ApiConfig.serverType;
  }

  // ============================================================
  // Extract Host
  // ============================================================

  String _extractHost(String url) {
    try {
      final uri = Uri.parse(url);

      if (uri.host.isNotEmpty) {
        return uri.host;
      }
    } catch (_) {}

    return url
        .replaceFirst('http://', '')
        .replaceFirst('https://', '')
        .split(':')
        .first;
  }

  // ============================================================
  // Dispose
  // ============================================================

  @override
  void dispose() {
    _localIpController.dispose();

    _onlineNgrokController.dispose();

    _onlineWebSocketIpController.dispose();

    super.dispose();
  }

  // ============================================================
  // Go To Splash
  // ============================================================

  void _goToSplash() {
    if (!mounted) return;

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const SplashScreen()));
  }

  // ============================================================
  // Save Local
  // ============================================================

  Future<void> _saveLocal() async {
    final ip = _localIpController.text.trim();

    if (!_isValidHost(ip)) {
      _showError('Please enter a valid laptop IP address.');

      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final serverUrl = 'http://$ip:8000';

      await ApiConfig.saveLocalServer(serverUrl: serverUrl, websocketHost: ip);

      if (!mounted) return;

      setState(() {
        _selectedServer = 'local';
      });

      debugPrint('========================================');
      debugPrint('LOCAL SERVER CONFIGURATION');
      debugPrint('API: ${ApiConfig.baseUrl}');
      debugPrint('WebSocket: ws://${ApiConfig.webSocketHost}:8080');
      debugPrint('========================================');

      _goToSplash();
    } catch (e) {
      _showError('Error saving Local Server: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // Save NGROK
  // ============================================================

  Future<void> _saveOnline() async {
    final ngrokUrl = _onlineNgrokController.text.trim();

    final websocketIp = _onlineWebSocketIpController.text.trim();

    if (!_isValidUrl(ngrokUrl)) {
      _showError('Please enter a valid NGROK URL.');

      return;
    }

    if (!_isValidHost(websocketIp)) {
      _showError('Please enter a valid laptop IP address for WebSocket.');

      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ApiConfig.saveOnlineServer(
        serverUrl: ngrokUrl,
        websocketHost: websocketIp,
      );

      if (!mounted) return;

      setState(() {
        _selectedServer = 'online';
      });

      debugPrint('========================================');
      debugPrint('NGROK SERVER CONFIGURATION');
      debugPrint('API: ${ApiConfig.baseUrl}');
      debugPrint('WebSocket: ws://${ApiConfig.webSocketHost}:8080');
      debugPrint('========================================');

      _goToSplash();
    } catch (e) {
      _showError('Error saving NGROK Server: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // Validate URL
  // ============================================================

  bool _isValidUrl(String value) {
    if (value.trim().isEmpty) {
      return false;
    }

    String url = value.trim();

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final uri = Uri.tryParse(url);

    if (uri == null) {
      return false;
    }

    return uri.host.isNotEmpty;
  }

  // ============================================================
  // Validate Host / IP
  // ============================================================

  bool _isValidHost(String value) {
    if (value.trim().isEmpty) {
      return false;
    }

    final host = value.trim();

    // IPv4
    final ipv4Regex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');

    if (ipv4Regex.hasMatch(host)) {
      final parts = host.split('.');

      return parts.every((part) {
        final number = int.tryParse(part);

        return number != null && number >= 0 && number <= 255;
      });
    }

    // Allow hostname
    final uri = Uri.tryParse('http://$host');

    return uri != null && uri.host.isNotEmpty;
  }

  // ============================================================
  // Error
  // ============================================================

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 30),

              // ==================================================
              // Header
              // ==================================================
              Center(
                child: Column(
                  children: const [
                    Icon(
                      Icons.dns_outlined,
                      size: 65,
                      color: Color(0xFF6C28E7),
                    ),

                    SizedBox(height: 16),

                    Text(
                      'Server Configuration',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Choose the server you want to use',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // ==================================================
              // LOCAL
              // ==================================================
              _buildLocalCard(),

              const SizedBox(height: 20),

              // ==================================================
              // NGROK
              // ==================================================
              _buildNgrokCard(),

              const SizedBox(height: 30),

              // ==================================================
              // Information
              // ==================================================
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: Colors.grey.shade100,

                  borderRadius: BorderRadius.circular(12),
                ),

                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Icon(Icons.info_outline, color: Colors.grey),

                    SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'Local: API and WebSocket use your laptop IP.\n\n'
                        'NGROK: API uses the NGROK URL, while '
                        'WebSocket uses your laptop IP directly.',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ==================================================
              // Current Server
              // ==================================================
              Center(
                child: Text(
                  'Current server: '
                  '${ApiConfig.serverType.toUpperCase()}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Local Card
  // ============================================================

  Widget _buildLocalCard() {
    final bool isSelected = _selectedServer == 'local';

    const Color color = Colors.orange;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),

      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.07) : Colors.grey.shade50,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: isSelected ? color : Colors.grey.shade300,

          width: isSelected ? 2 : 1,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _buildTitle(
            title: 'Local Server',
            subtitle: isSelected
                ? 'Currently selected'
                : 'Use your laptop directly',
            icon: Icons.computer_outlined,
            color: color,
            isSelected: isSelected,
          ),

          const SizedBox(height: 18),

          TextField(
            controller: _localIpController,

            enabled: !_isSaving,

            keyboardType: TextInputType.number,

            decoration: InputDecoration(
              labelText: 'Laptop IP Address',

              hintText: '192.168.1.102',

              prefixIcon: const Icon(Icons.computer),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: color, width: 2),
              ),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'API: Port 8000   •   WebSocket: Port 8080',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),

          const SizedBox(height: 14),

          _buildButton(
            color: color,
            text: 'Use Local Server',
            onPressed: _isSaving ? null : _saveLocal,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NGROK Card
  // ============================================================

  Widget _buildNgrokCard() {
    final bool isSelected = _selectedServer == 'online';

    const Color color = Color(0xFF6C28E7);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),

      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.07) : Colors.grey.shade50,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: isSelected ? color : Colors.grey.shade300,

          width: isSelected ? 2 : 1,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _buildTitle(
            title: 'NGROK Server',
            subtitle: isSelected
                ? 'Currently selected'
                : 'Public API + local WebSocket',
            icon: Icons.cloud_outlined,
            color: color,
            isSelected: isSelected,
          ),

          const SizedBox(height: 18),

          // ------------------------------------------------------
          // NGROK URL
          // ------------------------------------------------------
          TextField(
            controller: _onlineNgrokController,

            enabled: !_isSaving,

            keyboardType: TextInputType.url,

            decoration: InputDecoration(
              labelText: 'NGROK URL',

              hintText: 'https://xxxxx.ngrok-free.dev',

              prefixIcon: const Icon(Icons.public),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: color, width: 2),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // ------------------------------------------------------
          // WebSocket IP
          // ------------------------------------------------------
          TextField(
            controller: _onlineWebSocketIpController,

            enabled: !_isSaving,

            keyboardType: TextInputType.number,

            decoration: InputDecoration(
              labelText: 'Laptop IP for WebSocket',

              hintText: '192.168.1.102',

              prefixIcon: const Icon(Icons.router_outlined),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: color, width: 2),
              ),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'API → NGROK   •   WebSocket → Laptop IP:8080',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),

          const SizedBox(height: 14),

          _buildButton(
            color: color,
            text: 'Use NGROK Server',
            onPressed: _isSaving ? null : _saveOnline,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Title
  // ============================================================

  Widget _buildTitle({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isSelected,
  }) {
    return Row(
      children: [
        Container(
          width: 45,
          height: 45,

          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),

          child: Icon(icon, color: color),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? color : Colors.grey,
                ),
              ),
            ],
          ),
        ),

        if (isSelected) Icon(Icons.check_circle, color: color),
      ],
    );
  }

  // ============================================================
  // Button
  // ============================================================

  Widget _buildButton({
    required Color color,
    required String text,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,

      child: ElevatedButton(
        onPressed: onPressed,

        style: ElevatedButton.styleFrom(
          backgroundColor: color,

          foregroundColor: Colors.white,

          padding: const EdgeInsets.symmetric(vertical: 14),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        child: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,

                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
