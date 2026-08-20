import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/screens/start/splash_screen.dart';

class IpConfigScreen extends StatefulWidget {
  const IpConfigScreen({super.key});

  @override
  State<IpConfigScreen> createState() => _IpConfigScreenState();
}

class _IpConfigScreenState extends State<IpConfigScreen> {
  late TextEditingController _ipController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // نعرض الرابط الحالي بدون /api/ وبدون البروتوكول لتسهيل التعديل
    String display = ApiConfig.baseUrl
        .replaceFirst('/api/', '')
        .replaceFirst(RegExp(r'^https?://'), '');
    _ipController = TextEditingController(text: display);
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  void _goToSplash() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SplashScreen()),
      );
    }
  }

  Future<void> _saveAndContinue() async {
    var input = _ipController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال عنوان الخادم')),
      );
      return;
    }

    // إضافة البروتوكول إذا لم يكن موجوداً
    if (!input.startsWith('http://') && !input.startsWith('https://')) {
      input = 'https://$input';
    }

    // إزالة أي شرطة مائلة زائدة في النهاية
    if (input.endsWith('/')) {
      input = input.substring(0, input.length - 1);
    }

    final apiBaseUrl = '$input/api/';
    final storageUrl = input;

    setState(() => _isSaving = true);

    try {
      await ApiConfig.save(apiBaseUrl: apiBaseUrl, storageUrl: storageUrl);
      if (mounted) {
        _goToSplash();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ في الحفظ: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.dns, size: 64, color: Color(0xFF6C28E7)),
                const SizedBox(height: 16),
                const Text(
                  'إعدادات الخادم',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'أدخل عنوان الخادم (مع أو بدون https://)',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _ipController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.language),
                    // تم إزالة prefixText
                    hintText: 'swirl-prankish-disprove.ngrok-free.dev',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving ? null : _goToSplash,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('استخدم الحالي'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveAndContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C28E7),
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
                            : const Text('حفظ والمتابعة'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
